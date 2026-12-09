import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/domain/repositories/commercial_repository.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_networks_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_pos_use_case.dart';
import 'package:netsales/features/workspace/presentation/controllers/pos_workspace_controller.dart';
import 'package:netsales/features/workspace/presentation/controllers/workspace_entity_picker_controller.dart';
import 'package:netsales/features/workspace/presentation/flows/workspace_entity_picker_coordinator.dart';
import 'package:netsales/features/workspace/presentation/widgets/workspace_entity_picker_sheet.dart';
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

class _PickerRepository implements CommercialRepository {
  _PickerRepository({this.pendingNetworks, this.pendingPositions});

  final Completer<List<NetworkEntity>>? pendingNetworks;
  final Completer<List<PosEntity>>? pendingPositions;

  @override
  Future<List<NetworkEntity>> getMyNetworks() =>
      pendingNetworks?.future ?? Future.value(const [_network]);

  @override
  Future<List<PosEntity>> getMyPos() =>
      pendingPositions?.future ?? Future.value(const [_pos]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

UserModel _dualScopeUser() => UserModel.fromJson({
  'user_id': 900,
  'user_full_name': 'Dual Workspace User',
  'user_phone_number': '770000900',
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

WorkspaceEntityPickerController _createPicker(CommercialRepository repository) {
  return WorkspaceEntityPickerController(
    getMyNetworksUseCase: GetMyNetworksUseCase(repository),
    getMyPosUseCase: GetMyPosUseCase(repository),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    Get.reset();
    PermissionService.instance.clear();
    SessionService.instance.user.value = null;
  });

  testWidgets(
    'POS workspace opens the shared picker with POS scope and no Network management actions',
    (tester) async {
      await _prepareServices(AppWorkspace.pos);
      final networkCompleter = Completer<List<NetworkEntity>>();
      final posCompleter = Completer<List<PosEntity>>();
      final picker = _createPicker(
        _PickerRepository(
          pendingNetworks: networkCompleter,
          pendingPositions: posCompleter,
        ),
      );
      Get.put<WorkspaceEntityPickerController>(picker);

      // Simulate the previous Network membership still being bound while the
      // POS shell opens the shared entity picker.
      WorkspaceService.to.bindActiveMembership(RoleScope.network, 10);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) => GetMaterialApp(
            theme: AppThemes.light,
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => const WorkspaceEntityPickerCoordinator()
                      .open(context, AppWorkspace.pos),
                  child: const Text('فتح منتقي الكيانات'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('فتح منتقي الكيانات'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      final sheetFinder = find.byType(WorkspaceEntityPickerSheet);
      expect(sheetFinder, findsOneWidget);
      expect(
        tester.widget<WorkspaceEntityPickerSheet>(sheetFinder).currentWorkspace,
        AppWorkspace.pos,
      );
      expect(find.text('إدارة شبكاتي'), findsNothing);
      expect(find.text('إضافة شبكة أخرى'), findsNothing);

      // Complete the entity queries, then bind the exact active POS tenant as
      // PosWorkspaceController does after its authorized POS list is resolved.
      networkCompleter.complete(const [_network]);
      posCompleter.complete(const [_pos]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      WorkspaceService.to.bindActiveMembership(RoleScope.pos, 20);
      await tester.pump();

      expect(find.text('إدارة شبكاتي'), findsNothing);
      expect(find.text('إضافة شبكة أخرى'), findsNothing);
      expect(find.text('إدارة نقاط بيعي'), findsOneWidget);
      expect(find.text('إضافة نقطة بيع أخرى'), findsOneWidget);

      // Browsing the Network tab must not grant Network management actions
      // until the user has actually entered the Network workspace.
      await tester.tap(find.text('شبكاتك'));
      await tester.pump();
      expect(find.text('شبكة الاختبار'), findsOneWidget);
      expect(find.text('إدارة شبكاتي'), findsNothing);
      expect(find.text('إضافة شبكة أخرى'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  test('POS picker does not recreate a disposed POS workspace controller while Network is active', () async {
    await _prepareServices(AppWorkspace.network);
    Get.lazyPut<PosWorkspaceController>(
      () => throw StateError(
        'An inactive POS workspace controller must not be recreated.',
      ),
      fenix: true,
    );

    final picker = _createPicker(_PickerRepository());
    expect(picker.activePosId, 20);
    expect(picker.activeNetworkId, 10);
  });

  test('the selected workspace is tracked by identity rather than a mutable list index', () async {
    await _prepareServices(AppWorkspace.network);
    final picker = _createPicker(_PickerRepository());

    picker.selectWorkspaceSegment(1);
    expect(picker.selectedWorkspace, AppWorkspace.pos);

    // The Network capability may be removed from the authenticated user
    // while a session/profile refresh is in flight. POS must remain selected
    // instead of inheriting the old index and accidentally selecting Network.
    SessionService.to.user.value = UserModel.fromJson({
      'user_id': 900,
      'user_full_name': 'POS Only User',
      'user_phone_number': '770000900',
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

    expect(picker.selectedWorkspace, AppWorkspace.pos);
    expect(picker.selectedSegment, 0);
  });
}
