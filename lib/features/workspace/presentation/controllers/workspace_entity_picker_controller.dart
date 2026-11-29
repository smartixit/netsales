import 'dart:async';

import 'package:get/get.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/enums/app_workspace.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/services/workspace_service.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_networks_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_pos_use_case.dart';
import 'package:netsales/features/workspace/presentation/controllers/network_workspace_controller.dart';
import 'package:netsales/features/workspace/presentation/controllers/pos_workspace_controller.dart';
import 'package:netsales/features/workspace/presentation/controllers/workspace_coordinator_controller.dart';
import 'package:netsales/features/workspace/presentation/mappers/workspace_network_picker_mapper.dart';
import 'package:netsales/features/workspace/presentation/mappers/workspace_pos_picker_mapper.dart';
import 'package:netsales/features/workspace/presentation/models/workspace_network_picker_item_view_model.dart';
import 'package:netsales/features/workspace/presentation/models/workspace_pos_picker_item_view_model.dart';

class WorkspaceEntityPickerController extends GetxController {
  WorkspaceEntityPickerController({
    required this.getMyNetworksUseCase,
    required this.getMyPosUseCase,
  });

  final GetMyNetworksUseCase getMyNetworksUseCase;
  final GetMyPosUseCase getMyPosUseCase;

  static WorkspaceEntityPickerController get to =>
      Get.find<WorkspaceEntityPickerController>();

  final RxList<NetworkEntity> networks = <NetworkEntity>[].obs;
  final RxList<PosEntity> pointsOfSale = <PosEntity>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  final RxInt selectedSegment = 0.obs;

  int _generation = 0;
  bool _reloadRequested = false;

  List<WorkspaceNetworkPickerItemViewModel> get networkItems =>
      WorkspaceNetworkPickerMapper.map(networks);

  List<WorkspacePosPickerItemViewModel> get posItems =>
      WorkspacePosPickerMapper.map(pointsOfSale);

  bool get canCreateNetwork =>
      PermissionService.to.can(AppPermissions.networksCreate);

  bool get canCreatePos =>
      PermissionService.to.can(AppPermissions.posCreate);

  bool get canViewNetworks =>
      PermissionService.to.can(AppPermissions.networksView);

  bool get canViewPos =>
      PermissionService.to.can(AppPermissions.posView);

  void prepareForWorkspace(AppWorkspace workspace) {
    selectedSegment.value = workspace == AppWorkspace.network ? 0 : 1;
    if (networks.isEmpty && pointsOfSale.isEmpty && !isLoading.value) {
      unawaited(loadEntities());
    }
  }

  Future<void> openNetworkCreation() async {
    if (!canCreateNetwork || isClosed) return;
    Get.back<void>();
    final created = await Get.toNamed<bool>(AppRoutes.networkEntityCreate);
    if (created == true && !isClosed) {
      await loadEntities(forceSkeleton: true);
    }
  }

  Future<void> openPosCreation() async {
    if (!canCreatePos || isClosed) return;
    Get.back<void>();
    final created = await Get.toNamed<bool>(AppRoutes.posEntityCreate);
    if (created == true && !isClosed) {
      await loadEntities(forceSkeleton: true);
    }
  }

  Future<void> openNetworkDirectory() async {
    if (!canViewNetworks || isClosed) return;
    Get.back<void>();
    await Get.toNamed<void>(AppRoutes.networkEntityDirectory);
  }

  Future<void> openPosDirectory() async {
    if (!canViewPos || isClosed) return;
    Get.back<void>();
    await Get.toNamed<void>(AppRoutes.posEntityDirectory);
  }

  Future<void> loadEntities({bool forceSkeleton = false}) async {
    if (isLoading.value) {
      _reloadRequested = true;
      return;
    }
    final generation = ++_generation;
    if (forceSkeleton || (networks.isEmpty && pointsOfSale.isEmpty)) {
      isLoading.value = true;
    }
    errorMessage.value = null;

    Object? networkFailure;
    Object? posFailure;

    try {
      List<NetworkEntity>? networkResult;
      List<PosEntity>? posResult;
      await Future.wait<void>([
        getMyNetworksUseCase().then<void>(
          (value) => networkResult = value,
          onError: (Object error) => networkFailure = error,
        ),
        getMyPosUseCase().then<void>(
          (value) => posResult = value,
          onError: (Object error) => posFailure = error,
        ),
      ]);

      if (generation != _generation || isClosed) return;
      networks.assignAll(networkResult ?? const <NetworkEntity>[]);
      pointsOfSale.assignAll(posResult ?? const <PosEntity>[]);

      final failure = networkFailure ?? posFailure;
      if (failure != null) {
        errorMessage.value = AppException.sanitizeMessage(
          failure,
          fallback: 'تعذر تحميل بعض الكيانات المرتبطة بالحساب.',
        );
      }
    } finally {
      if (generation == _generation && !isClosed) {
        isLoading.value = false;
        if (_reloadRequested) {
          _reloadRequested = false;
          unawaited(loadEntities(forceSkeleton: true));
        }
      }
    }
  }

  bool get canSwitchWorkspace =>
      Get.isRegistered<WorkspaceCoordinatorController>() &&
      WorkspaceCoordinatorController.to.canSwitchWorkspace;

  String get switchWorkspaceTooltip =>
      WorkspaceCoordinatorController.to.switchWorkspaceTooltip;

  Future<void> toggleWorkspace() async {
    if (!Get.isRegistered<WorkspaceCoordinatorController>()) return;
    Get.back<void>();
    await WorkspaceCoordinatorController.to.toggleWorkspace();
  }

  int? get activeNetworkId {
    if (Get.isRegistered<NetworkWorkspaceController>()) {
      return Get.find<NetworkWorkspaceController>().selectedNetworkId.value;
    }
    return WorkspaceService.to.savedActiveNetworkId;
  }

  int? get activePosId {
    if (Get.isRegistered<PosWorkspaceController>()) {
      return Get.find<PosWorkspaceController>().activePos.value?.posId;
    }
    return WorkspaceService.to.savedActivePosId;
  }

  Future<void> selectNetworkById(int networkId) async {
    final network = networks.firstWhereOrNull(
      (item) => item.networkId == networkId,
    );
    if (network == null) return;

    if (Get.isRegistered<NetworkWorkspaceController>()) {
      Get.back<void>();
      await Get.find<NetworkWorkspaceController>().selectNetwork(
        network.networkId,
      );
      return;
    }

    await WorkspaceService.to.saveActiveNetworkId(network.networkId);
    if (Get.isRegistered<WorkspaceCoordinatorController>()) {
      Get.back<void>();
      await WorkspaceCoordinatorController.to.switchWorkspace(
        AppWorkspace.network,
      );
    }
  }

  Future<void> selectPosById(int posId) async {
    final pos = pointsOfSale.firstWhereOrNull((item) => item.posId == posId);
    if (pos == null) return;

    if (Get.isRegistered<PosWorkspaceController>()) {
      Get.back<void>();
      await Get.find<PosWorkspaceController>().selectPos(pos);
      return;
    }

    await WorkspaceService.to.saveActivePosId(pos.posId);
    Get.back<void>();
    if (Get.isRegistered<WorkspaceCoordinatorController>()) {
      await WorkspaceCoordinatorController.to.switchWorkspace(AppWorkspace.pos);
    }
  }
}
