import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/models/user_model.dart';
import 'package:netsales/core/enums/app_workspace.dart';
import 'package:netsales/core/enums/role_scope.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/services/session_service.dart';
import 'package:netsales/core/services/storage_service.dart';
import 'package:netsales/core/services/workspace_service.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/repositories/commercial_repository.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_networks_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_pos_use_case.dart';
import 'package:netsales/features/workspace/domain/entities/network_workspace_overview_entity.dart';
import 'package:netsales/features/workspace/domain/repositories/network_workspace_repository.dart';
import 'package:netsales/features/workspace/domain/usecases/get_network_workspace_overview_use_case.dart';
import 'package:netsales/features/workspace/presentation/controllers/network_workspace_controller.dart';
import 'package:netsales/features/workspace/presentation/controllers/workspace_entity_picker_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MultipleNetworksRepository implements CommercialRepository {
  List<NetworkEntity> networks = const [
    NetworkEntity(
      networkId: 10,
      ownerId: 1,
      networkName: 'الشبكة الأولى',
      networkPhoneNumber: '700000010',
    ),
    NetworkEntity(
      networkId: 20,
      ownerId: 1,
      networkName: 'الشبكة الثانية',
      networkPhoneNumber: '700000020',
    ),
  ];

  @override
  Future<List<NetworkEntity>> getMyNetworks() async => networks;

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
      generatedAt: '2026-11-21T10:00:00+03:00',
      periodKey: period,
      timezone: 'Asia/Aden',
      periodDays: 30,
      periodFrom: '2026-10-22',
      periodTo: '2026-11-21',
      sales: null,
      pointsOfSale: null,
      requests: null,
      packages: null,
      expenses: null,
      recentPendingRequests: const [],
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    await StorageService.instance.init();
    Get.put<StorageService>(StorageService.instance);
    Get.put<PermissionService>(PermissionService.instance);
    Get.put<WorkspaceService>(WorkspaceService.instance);
    Get.put<SessionService>(SessionService.instance);
    await SessionService.instance.init();
    await WorkspaceService.instance.init();
  });

  tearDown(Get.reset);

  test('selects the first authorized network when the saved network is no longer available', () async {
    await WorkspaceService.instance.saveActiveNetworkId(999);

    final controller = NetworkWorkspaceController(
      getMyNetworksUseCase: GetMyNetworksUseCase(_MultipleNetworksRepository()),
      getOverviewUseCase: GetNetworkWorkspaceOverviewUseCase(
        _NetworkOverviewRepository(),
      ),
    );
    controller.isLoadingOverview.value = true;

    await controller.loadWorkspace();

    expect(controller.networks, hasLength(2));
    expect(controller.selectedNetworkId.value, 10);
    expect(controller.overview.value?.networkId, 10);
    expect(controller.networksError.value, isNull);
    expect(controller.overviewError.value, isNull);
    expect(controller.isLoadingNetworks.value, isFalse);
    expect(controller.isLoadingOverview.value, isFalse);
  });

  test(
    'refreshes the selected network logo without resetting workspace state',
    () async {
      await WorkspaceService.instance.saveActiveNetworkId(10);
      final repository = _MultipleNetworksRepository();
      final controller = NetworkWorkspaceController(
        getMyNetworksUseCase: GetMyNetworksUseCase(repository),
        getOverviewUseCase: GetNetworkWorkspaceOverviewUseCase(
          _NetworkOverviewRepository(),
        ),
      );

      await controller.loadWorkspace();
      final loadedOverview = controller.overview.value;

      repository.networks = [
        const NetworkEntity(
          networkId: 10,
          ownerId: 1,
          networkName: 'الشبكة الأولى',
          networkPhoneNumber: '700000010',
          networkProfileLogoUrl: 'https://cdn.example/network-new.png',
        ),
        const NetworkEntity(
          networkId: 20,
          ownerId: 1,
          networkName: 'الشبكة الثانية',
          networkPhoneNumber: '700000020',
        ),
      ];

      await controller.refreshNetworkSnapshot(10);

      expect(controller.selectedNetworkId.value, 10);
      expect(controller.entityLogo, 'https://cdn.example/network-new.png');
      expect(controller.overview.value, same(loadedOverview));
    },
  );

  test(
    'routes dashboard shortcuts to their matching Network destinations',
    () async {
      final controller = NetworkWorkspaceController(
        getMyNetworksUseCase: GetMyNetworksUseCase(
          _MultipleNetworksRepository(),
        ),
        getOverviewUseCase: GetNetworkWorkspaceOverviewUseCase(
          _NetworkOverviewRepository(),
        ),
      );

      PermissionService.to.setWorkspaceContext(
        scope: RoleScope.network,
        tenantId: 10,
        roleKey: 'NETWORK_OWNER',
        permissions: const [AppPermissions.networkMembersView],
      );

      controller.onMetricTap('pos');
      expect(controller.selectedNavIndex.value, 2);
      expect(controller.selectedMobileNavIndex.value, 2);

      controller.openWholesaleInvoices();
      expect(controller.selectedNavIndex.value, 5);

      controller.openOperatingExpenses();
      expect(controller.selectedNavIndex.value, 6);

      controller.openTeamManagement();
      expect(controller.selectedNavIndex.value, 7);

      controller.openOperationalReports();
      expect(controller.selectedNavIndex.value, 8);
      expect(controller.selectedMobileNavIndex.value, -1);

      PermissionService.to.setWorkspaceContext(
        scope: RoleScope.network,
        tenantId: 10,
        roleKey: 'NETWORK_OWNER',
        permissions: const [],
      );
      controller.openOperationalReports();
      expect(controller.selectedNavIndex.value, 7);
    },
  );

  test('billing entry is restricted to the active network owner role', () {
    PermissionService.to.setWorkspaceContext(
      scope: RoleScope.network,
      tenantId: 10,
      roleKey: 'NETWORK_OWNER',
      permissions: const [],
    );
    final ownerController = NetworkWorkspaceController(
      getMyNetworksUseCase: GetMyNetworksUseCase(_MultipleNetworksRepository()),
      getOverviewUseCase: GetNetworkWorkspaceOverviewUseCase(
        _NetworkOverviewRepository(),
      ),
    );
    expect(ownerController.canManageBilling, isTrue);

    PermissionService.to.setWorkspaceContext(
      scope: RoleScope.network,
      tenantId: 10,
      roleKey: 'NETWORK_ACCOUNTANT',
      permissions: const [],
    );
    expect(ownerController.canManageBilling, isFalse);
  });

  test('keeps the saved network when it is still authorized', () async {
    await WorkspaceService.instance.saveActiveNetworkId(20);

    final controller = NetworkWorkspaceController(
      getMyNetworksUseCase: GetMyNetworksUseCase(_MultipleNetworksRepository()),
      getOverviewUseCase: GetNetworkWorkspaceOverviewUseCase(
        _NetworkOverviewRepository(),
      ),
    );

    await controller.loadWorkspace();

    expect(controller.selectedNetworkId.value, 20);
    expect(controller.overview.value?.networkId, 20);
  });

  testWidgets('opens details for the active Network id', (tester) async {
    Get.testMode = true;
    addTearDown(() => Get.testMode = false);

    final controller = NetworkWorkspaceController(
      getMyNetworksUseCase: GetMyNetworksUseCase(_MultipleNetworksRepository()),
      getOverviewUseCase: GetNetworkWorkspaceOverviewUseCase(
        _NetworkOverviewRepository(),
      ),
    );
    controller.networks.assignAll([
      const NetworkEntity(
        networkId: 20,
        ownerId: 1,
        networkName: 'الشبكة الثانية',
        networkPhoneNumber: '700000020',
      ),
    ]);
    controller.selectedNetworkId.value = 20;

    await tester.pumpWidget(
      GetMaterialApp(
        getPages: [
          GetPage<bool?>(
            name: AppRoutes.networkEntityDetails,
            page: () => Scaffold(
              body: Text('network details: ${Get.parameters['id']}'),
            ),
          ),
        ],
        home: Builder(
          builder: (_) => Scaffold(
            body: TextButton(
              onPressed: controller.openActiveNetworkDetails,
              child: const Text('open network'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('open network'));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, '/network/entities/20');
    expect(find.text('network details: 20'), findsOneWidget);
  });

  testWidgets('does not open Network details without a valid active id', (
    tester,
  ) async {
    Get.testMode = true;
    addTearDown(() => Get.testMode = false);

    final controller = NetworkWorkspaceController(
      getMyNetworksUseCase: GetMyNetworksUseCase(_MultipleNetworksRepository()),
      getOverviewUseCase: GetNetworkWorkspaceOverviewUseCase(
        _NetworkOverviewRepository(),
      ),
    );
    controller.networks.assignAll([
      const NetworkEntity(
        networkId: 0,
        ownerId: 1,
        networkName: 'شبكة غير صالحة',
        networkPhoneNumber: '700000000',
      ),
    ]);
    controller.selectedNetworkId.value = 0;

    await tester.pumpWidget(
      GetMaterialApp(
        getPages: [
          GetPage<bool?>(
            name: AppRoutes.networkEntityDetails,
            page: () => const Scaffold(body: Text('network details')),
          ),
        ],
        home: Builder(
          builder: (_) => Scaffold(
            body: TextButton(
              onPressed: controller.openActiveNetworkDetails,
              child: const Text('open network'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('open network'));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, '/');
    expect(find.text('network details'), findsNothing);
  });

  group('Workspace entity picker directory permissions', () {
    late WorkspaceEntityPickerController pickerController;

    setUp(() {
      pickerController = WorkspaceEntityPickerController(
        getMyNetworksUseCase: GetMyNetworksUseCase(
          _MultipleNetworksRepository(),
        ),
        getMyPosUseCase: GetMyPosUseCase(_MultipleNetworksRepository()),
      );
    });

    tearDown(() {
      pickerController.onClose();
      PermissionService.to.clearWorkspaceContext();
    });

    test('network-only workspace picker does not offer POS workspace tab', () {
      SessionService.to.user.value = UserModel.fromJson({
        'user_id': 700,
        'user_full_name': 'Network Scope',
        'user_phone_number': '700000700',
        'workspace_roles': [
          {
            'scope': 'NETWORK',
            'tenant_id': 10,
            'role_key': 'NETWORK_OWNER',
            'role_name': 'Network Owner',
          },
        ],
      });

      expect(pickerController.availableWorkspaces, [AppWorkspace.network]);
      expect(pickerController.canAccessPosWorkspace, isFalse);
    });

    test('dual-scope user receives both picker tabs', () {
      SessionService.to.user.value = UserModel.fromJson({
        'user_id': 701,
        'user_full_name': 'Dual Scope',
        'user_phone_number': '700000701',
        'workspace_roles': [
          {
            'scope': 'NETWORK',
            'tenant_id': 10,
            'role_key': 'NETWORK_OWNER',
            'role_name': 'Network Owner',
          },
          {
            'scope': 'POS',
            'tenant_id': 20,
            'role_key': 'POS_AGENT',
            'role_name': 'POS Agent',
          },
        ],
      });

      expect(pickerController.availableWorkspaces, [
        AppWorkspace.network,
        AppWorkspace.pos,
      ]);
    });

    test(
      'network management visibility uses the active network tenant membership',
      () async {
        SessionService.to.user.value = UserModel.fromJson({
          'user_id': 710,
          'user_full_name': 'Network Scope',
          'user_phone_number': '700000710',
          'workspace_roles': [
            {
              'scope': 'NETWORK',
              'tenant_id': 10,
              'role_key': 'NETWORK_OWNER',
              'role_name': 'Network Owner',
              'permissions': [AppPermissions.networksView],
            },
          ],
        });
        WorkspaceService.to.currentWorkspace.value = AppWorkspace.network;
        await WorkspaceService.to.saveActiveNetworkId(10);
        WorkspaceService.to.bindActiveMembership(RoleScope.network, 10);

        expect(pickerController.canViewNetworks, isTrue);
        expect(pickerController.canCreateNetwork, isFalse);
        expect(pickerController.canViewPos, isFalse);
        expect(pickerController.canCreatePos, isFalse);
      },
    );

    test(
      'POS management visibility uses the active POS tenant membership',
      () async {
        SessionService.to.user.value = UserModel.fromJson({
          'user_id': 711,
          'user_full_name': 'POS Scope',
          'user_phone_number': '700000711',
          'workspace_roles': [
            {
              'scope': 'POS',
              'tenant_id': 20,
              'role_key': 'POS_AGENT',
              'role_name': 'POS Agent',
              'permissions': [AppPermissions.posView],
            },
          ],
        });
        WorkspaceService.to.currentWorkspace.value = AppWorkspace.pos;
        await WorkspaceService.to.saveActivePosId(20);
        WorkspaceService.to.bindActiveMembership(RoleScope.pos, 20);

        expect(pickerController.canViewPos, isTrue);
        expect(pickerController.canCreatePos, isFalse);
        expect(pickerController.canViewNetworks, isFalse);
        expect(pickerController.canCreateNetwork, isFalse);
      },
    );
  });
}
