import 'dart:async';

import 'package:get/get.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/enums/app_workspace.dart';
import 'package:netsales/core/enums/role_scope.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/services/session_service.dart';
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
  final Rxn<AppWorkspace> _selectedWorkspace = Rxn<AppWorkspace>();

  int _generation = 0;
  bool _reloadRequested = false;

  List<WorkspaceNetworkPickerItemViewModel> get networkItems =>
      WorkspaceNetworkPickerMapper.map(networks);

  List<WorkspacePosPickerItemViewModel> get posItems =>
      WorkspacePosPickerMapper.map(pointsOfSale);

  bool _canForActiveWorkspace(
    AppWorkspace workspace,
    RoleScope scope,
    String permission,
  ) {
    if (WorkspaceService.to.activeWorkspace != workspace) return false;

    final tenantId = switch (scope) {
      RoleScope.network => WorkspaceService.to.savedActiveNetworkId,
      RoleScope.pos => WorkspaceService.to.savedActivePosId,
      RoleScope.platform || RoleScope.unknown => null,
    };
    if (tenantId == null || tenantId <= 0) return false;

    return PermissionService.to.canForTenant(scope, tenantId, permission) &&
        WorkspaceService.to.hasPermissionForTenant(scope, tenantId, permission);
  }

  bool get canCreateNetwork => _canForActiveWorkspace(
    AppWorkspace.network,
    RoleScope.network,
    AppPermissions.networksCreate,
  );

  bool get canCreatePos => _canForActiveWorkspace(
    AppWorkspace.pos,
    RoleScope.pos,
    AppPermissions.posCreate,
  );

  bool get canViewNetworks => _canForActiveWorkspace(
    AppWorkspace.network,
    RoleScope.network,
    AppPermissions.networksView,
  );

  bool get canViewPos => _canForActiveWorkspace(
    AppWorkspace.pos,
    RoleScope.pos,
    AppPermissions.posView,
  );

  bool get canAccessNetworkWorkspace =>
      WorkspaceService.to.hasNetworkWorkspace(SessionService.to.currentUser);

  bool get canAccessPosWorkspace =>
      WorkspaceService.to.hasPosWorkspace(SessionService.to.currentUser);

  List<AppWorkspace> get availableWorkspaces => [
    if (canAccessNetworkWorkspace) AppWorkspace.network,
    if (canAccessPosWorkspace) AppWorkspace.pos,
  ];

  AppWorkspace? get selectedWorkspace {
    final available = availableWorkspaces;
    if (available.isEmpty) return null;

    final selected = _selectedWorkspace.value;
    if (selected != null && available.contains(selected)) return selected;

    final active = WorkspaceService.to.activeWorkspace;
    if (available.contains(active)) return active;

    return available.first;
  }

  int get selectedSegment {
    final selected = selectedWorkspace;
    if (selected == null) return 0;
    final index = availableWorkspaces.indexOf(selected);
    return index < 0 ? 0 : index;
  }

  void selectWorkspaceSegment(int index) {
    final available = availableWorkspaces;
    if (index >= 0 && index < available.length) {
      _selectedWorkspace.value = available[index];
    }
  }

  void prepareForWorkspace(AppWorkspace workspace) {
    final available = availableWorkspaces;
    _selectedWorkspace.value = available.contains(workspace)
        ? workspace
        : (available.contains(WorkspaceService.to.activeWorkspace)
              ? WorkspaceService.to.activeWorkspace
              : (available.isNotEmpty ? available.first : null));
    final needsNetworkLoad =
        available.contains(AppWorkspace.network) && networks.isEmpty;
    final needsPosLoad =
        available.contains(AppWorkspace.pos) && pointsOfSale.isEmpty;
    if ((needsNetworkLoad || needsPosLoad) && !isLoading.value) {
      unawaited(loadEntities());
    }
  }

  Future<void> openNetworkCreation() async {
    if (!canCreateNetwork || isClosed) return;
    Get.back<void>();
    await Get.toNamed<dynamic>(AppRoutes.networkEntityCreate);
    if (!isClosed) {
      await loadEntities(forceSkeleton: true);
    }
  }

  Future<void> openPosCreation() async {
    if (!canCreatePos || isClosed) return;
    Get.back<void>();
    await Get.toNamed<dynamic>(AppRoutes.posEntityCreate);
    if (!isClosed) {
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
    final accessNetwork = canAccessNetworkWorkspace;
    final accessPos = canAccessPosWorkspace;
    if (!accessNetwork) networks.clear();
    if (!accessPos) pointsOfSale.clear();
    if (!accessNetwork && !accessPos) {
      errorMessage.value = null;
      isLoading.value = false;
      return;
    }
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
        if (accessNetwork)
          getMyNetworksUseCase().then<void>(
            (value) => networkResult = value,
            onError: (Object error) => networkFailure = error,
          ),
        if (accessPos)
          getMyPosUseCase().then<void>(
            (value) => posResult = value,
            onError: (Object error) => posFailure = error,
          ),
      ]);

      if (generation != _generation || isClosed) return;
      if (accessNetwork) {
        networks.assignAll(networkResult ?? const <NetworkEntity>[]);
      }
      if (accessPos) {
        pointsOfSale.assignAll(posResult ?? const <PosEntity>[]);
      }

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

  bool isActiveWorkspace(AppWorkspace workspace) =>
      WorkspaceService.to.activeWorkspace == workspace;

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

  int? get activeNetworkId => WorkspaceService.to.savedActiveNetworkId;

  int? get activePosId => WorkspaceService.to.savedActivePosId;

  Future<void> selectNetworkById(int networkId) async {
    if (!canAccessNetworkWorkspace) return;
    final network = networks.firstWhereOrNull(
      (item) => item.networkId == networkId,
    );
    if (network == null) return;

    if (WorkspaceService.to.activeWorkspace == AppWorkspace.network &&
        Get.isRegistered<NetworkWorkspaceController>()) {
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
    if (!canAccessPosWorkspace) return;
    final pos = pointsOfSale.firstWhereOrNull((item) => item.posId == posId);
    if (pos == null) return;

    if (WorkspaceService.to.activeWorkspace == AppWorkspace.pos &&
        Get.isRegistered<PosWorkspaceController>()) {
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
