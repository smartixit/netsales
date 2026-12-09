import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/enums/app_workspace.dart';
import 'package:netsales/core/enums/role_scope.dart';
import 'package:netsales/core/models/user_model.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/services/session_service.dart';
import 'package:netsales/core/services/storage_service.dart';
import 'package:netsales/core/services/workspace_service.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/domain/repositories/commercial_repository.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_networks_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_pos_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_pos_networks_list_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/preview_network_pos_link_challenge_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/confirm_network_pos_link_challenge_use_case.dart';
import 'package:netsales/features/invoices/domain/repositories/invoice_repository.dart';
import 'package:netsales/features/invoices/domain/usecases/get_pos_invoices_use_case.dart';
import 'package:netsales/features/requests/domain/repositories/request_repository.dart';
import 'package:netsales/features/requests/domain/usecases/get_requests_use_case.dart';
import 'package:netsales/features/workspace/domain/entities/network_workspace_overview_entity.dart';
import 'package:netsales/features/workspace/domain/repositories/network_workspace_repository.dart';
import 'package:netsales/features/workspace/domain/usecases/get_network_workspace_overview_use_case.dart';
import 'package:netsales/features/workspace/presentation/controllers/network_workspace_controller.dart';
import 'package:netsales/features/workspace/presentation/controllers/pos_workspace_controller.dart';
import 'package:netsales/features/workspace/presentation/controllers/workspace_entity_picker_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _network = NetworkEntity(
  networkId: 10,
  ownerId: 1,
  networkName: 'شبكة الاختبار',
  networkPhoneNumber: '771000010',
);

const _pos = PosEntity(
  posId: 20,
  ownerId: 1,
  posUuid: 'POS-000020',
  posName: 'نقطة الاختبار',
  posPhoneNumber: '771000020',
);

class _PendingCommercialRepository implements CommercialRepository {
  Completer<List<NetworkEntity>>? networkResult;
  Completer<List<PosEntity>>? posResult;

  @override
  Future<List<NetworkEntity>> getMyNetworks() =>
      networkResult?.future ?? Future.value(const [_network]);

  @override
  Future<List<PosEntity>> getMyPos() =>
      posResult?.future ?? Future.value(const [_pos]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NetworkOverviewRepository implements NetworkWorkspaceRepository {
  @override
  Future<NetworkWorkspaceOverviewEntity> getOverview(
    int networkId, {
    required String period,
    String? from,
    String? to,
  }) async {
    return NetworkWorkspaceOverviewEntity(
      networkId: networkId,
      networkName: 'شبكة الاختبار',
      generatedAt: '2026-12-09T10:00:00+03:00',
      periodKey: period,
      timezone: 'Asia/Aden',
      periodDays: 30,
      periodFrom: '2026-11-10',
      periodTo: '2026-12-09',
      sales: null,
      pointsOfSale: null,
      requests: null,
      packages: null,
      expenses: null,
      recentPendingRequests: const [],
    );
  }
}

class _UnusedInvoiceRepository implements InvoiceRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnusedRequestRepository implements RequestRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

UserModel _dualScopeUser() => UserModel.fromJson({
  'user_id': 901,
  'user_full_name': 'Dual Workspace User',
  'user_phone_number': '770000901',
  'workspace_roles': [
    {
      'scope': 'NETWORK',
      'tenant_id': 10,
      'role_key': 'NETWORK_OWNER',
      'role_name': 'Network Owner',
      'permissions': [
        AppPermissions.networksView,
        AppPermissions.networksCreate,
      ],
    },
    {
      'scope': 'POS',
      'tenant_id': 20,
      'role_key': 'POS_AGENT',
      'role_name': 'POS Agent',
      'permissions': [AppPermissions.posView, AppPermissions.posCreate],
    },
  ],
});

Future<void> _prepareServices(AppWorkspace workspace) async {
  Get.reset();
  SharedPreferences.setMockInitialValues({});
  await StorageService.instance.init();

  Get.put<StorageService>(StorageService.instance);
  Get.put<PermissionService>(PermissionService.instance);
  Get.put<SessionService>(SessionService.instance);
  Get.put<WorkspaceService>(WorkspaceService.instance);

  PermissionService.instance.clear();
  SessionService.instance.user.value = _dualScopeUser();
  WorkspaceService.instance.currentWorkspace.value = workspace;
  await WorkspaceService.instance.saveActiveNetworkId(10);
  await WorkspaceService.instance.saveActivePosId(20);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    Get.reset();
    PermissionService.instance.clear();
    SessionService.instance.user.value = null;
  });

  test('Network workspace clears previous POS permissions until its Network tenant is resolved', () async {
    await _prepareServices(AppWorkspace.network);
    WorkspaceService.to.bindActiveMembership(RoleScope.pos, 20);
    expect(PermissionService.to.can(AppPermissions.posView), isTrue);
    expect(PermissionService.to.workspaceScope, RoleScope.pos);
    expect(PermissionService.to.workspaceTenantId, 20);

    final repository = _PendingCommercialRepository()
      ..networkResult = Completer<List<NetworkEntity>>();
    final picker = WorkspaceEntityPickerController(
      getMyNetworksUseCase: GetMyNetworksUseCase(repository),
      getMyPosUseCase: GetMyPosUseCase(repository),
    );
    expect(picker.canViewNetworks, isFalse);

    final controller = NetworkWorkspaceController(
      getMyNetworksUseCase: GetMyNetworksUseCase(repository),
      getOverviewUseCase: GetNetworkWorkspaceOverviewUseCase(
        _NetworkOverviewRepository(),
      ),
    );

    final loading = controller.loadWorkspace();

    expect(picker.canViewNetworks, isFalse);
    expect(PermissionService.to.hasWorkspaceContext, isFalse);
    expect(PermissionService.to.workspaceScope, RoleScope.unknown);
    expect(PermissionService.to.workspaceTenantId, isNull);
    expect(PermissionService.to.can(AppPermissions.posView), isFalse);
    expect(PermissionService.to.can(AppPermissions.networksView), isFalse);

    repository.networkResult!.complete(const [_network]);
    await loading;

    expect(controller.selectedNetworkId.value, 10);
    expect(PermissionService.to.workspaceScope, RoleScope.network);
    expect(PermissionService.to.workspaceTenantId, 10);
    expect(picker.canViewNetworks, isTrue);
    expect(PermissionService.to.can(AppPermissions.networksView), isTrue);
    expect(PermissionService.to.can(AppPermissions.networksCreate), isTrue);
    expect(PermissionService.to.can(AppPermissions.posView), isFalse);
    controller.onClose();
  });

  test('POS workspace clears previous Network permissions until its POS tenant is resolved', () async {
    await _prepareServices(AppWorkspace.pos);
    WorkspaceService.to.bindActiveMembership(RoleScope.network, 10);
    expect(PermissionService.to.can(AppPermissions.networksView), isTrue);
    expect(PermissionService.to.can(AppPermissions.networksCreate), isTrue);
    expect(PermissionService.to.workspaceScope, RoleScope.network);
    expect(PermissionService.to.workspaceTenantId, 10);

    final repository = _PendingCommercialRepository()
      ..posResult = Completer<List<PosEntity>>();
    final picker = WorkspaceEntityPickerController(
      getMyNetworksUseCase: GetMyNetworksUseCase(repository),
      getMyPosUseCase: GetMyPosUseCase(repository),
    );
    expect(picker.canViewNetworks, isFalse);
    expect(picker.canViewPos, isFalse);

    final controller = PosWorkspaceController(
      getMyPosUseCase: GetMyPosUseCase(repository),
      getPosNetworksListUseCase: GetPosNetworksListUseCase(repository),
      getPosInvoicesUseCase: GetPosInvoicesUseCase(_UnusedInvoiceRepository()),
      getRequestsUseCase: GetRequestsUseCase(_UnusedRequestRepository()),
      previewNetworkPosLinkChallengeUseCase:
          PreviewNetworkPosLinkChallengeUseCase(repository),
      confirmNetworkPosLinkChallengeUseCase:
          ConfirmNetworkPosLinkChallengeUseCase(repository),
    );

    final loading = controller.loadPosTenants();

    expect(picker.canViewNetworks, isFalse);
    expect(picker.canViewPos, isFalse);
    expect(PermissionService.to.hasWorkspaceContext, isFalse);
    expect(PermissionService.to.workspaceScope, RoleScope.unknown);
    expect(PermissionService.to.workspaceTenantId, isNull);
    expect(PermissionService.to.can(AppPermissions.networksView), isFalse);
    expect(PermissionService.to.can(AppPermissions.posView), isFalse);

    repository.posResult!.complete(const [_pos]);
    await loading;

    expect(controller.activePos.value?.posId, 20);
    expect(PermissionService.to.workspaceScope, RoleScope.pos);
    expect(PermissionService.to.workspaceTenantId, 20);
    expect(picker.canViewPos, isTrue);
    expect(picker.canViewNetworks, isFalse);
    expect(PermissionService.to.can(AppPermissions.posView), isTrue);
    expect(PermissionService.to.can(AppPermissions.posCreate), isTrue);
    expect(PermissionService.to.can(AppPermissions.networksView), isFalse);
    controller.onClose();
  });
}
