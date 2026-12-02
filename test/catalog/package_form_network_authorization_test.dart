import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/enums/role_scope.dart';
import 'package:netsales/core/models/user_model.dart';
import 'package:netsales/core/models/workspace_membership_model.dart';
import 'package:netsales/features/catalog/presentation/controllers/package_form_controller.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';

void main() {
  group('Package form network create authorization', () {
    test('excludes networks that are only visible through view permissions', () {
      const user = UserModel(
        userId: 77,
        userFullName: 'Network operator',
        userPhoneNumber: '770000077',
        workspaceMemberships: [
          WorkspaceMembershipModel(
            scope: RoleScope.network,
            tenantId: 10,
            roleKey: 'NETWORK_OWNER',
            roleName: 'Owner',
            permissions: [AppPermissions.voucherPackagesCreate],
          ),
          WorkspaceMembershipModel(
            scope: RoleScope.network,
            tenantId: 20,
            roleKey: 'NETWORK_USER',
            roleName: 'Member',
            permissions: [AppPermissions.voucherPackagesView],
          ),
          WorkspaceMembershipModel(
            scope: RoleScope.pos,
            tenantId: 30,
            roleKey: 'POS_AGENT',
            roleName: 'POS agent',
            permissions: [AppPermissions.voucherPackagesCreate],
          ),
        ],
      );

      const networks = [
        NetworkEntity(
          networkId: 10,
          ownerId: 100,
          networkName: 'Creatable network',
          networkPhoneNumber: '770000010',
        ),
        NetworkEntity(
          networkId: 20,
          ownerId: 200,
          networkName: 'View-only network',
          networkPhoneNumber: '770000020',
        ),
        NetworkEntity(
          networkId: 30,
          ownerId: 300,
          networkName: 'POS-only capability',
          networkPhoneNumber: '770000030',
        ),
        NetworkEntity(
          networkId: 40,
          ownerId: 400,
          networkName: 'Unrelated network',
          networkPhoneNumber: '770000040',
        ),
      ];

      final result = PackageFormController.filterCreatableNetworks(
        user: user,
        networks: networks,
      );

      expect(result.map((network) => network.networkId), [10]);
    });

    test('retains explicitly owned networks without an active membership row', () {
      const user = UserModel(
        userId: 77,
        userFullName: 'Network owner',
        userPhoneNumber: '770000077',
      );
      const networks = [
        NetworkEntity(
          networkId: 10,
          ownerId: 77,
          networkName: 'Owned network',
          networkPhoneNumber: '770000010',
        ),
        NetworkEntity(
          networkId: 20,
          ownerId: 200,
          networkName: 'Foreign network',
          networkPhoneNumber: '770000020',
        ),
      ];

      final result = PackageFormController.filterCreatableNetworks(
        user: user,
        networks: networks,
      );

      expect(result.map((network) => network.networkId), [10]);
    });

    test('returns no creatable networks when there is no owner or scoped grant', () {
      const user = UserModel(
        userId: 77,
        userFullName: 'Read-only member',
        userPhoneNumber: '770000077',
        workspaceMemberships: [
          WorkspaceMembershipModel(
            scope: RoleScope.network,
            tenantId: 20,
            roleKey: 'NETWORK_ACCOUNTANT',
            roleName: 'Accountant',
            permissions: [AppPermissions.voucherPackagesView],
          ),
        ],
      );
      const networks = [
        NetworkEntity(
          networkId: 20,
          ownerId: 200,
          networkName: 'View-only network',
          networkPhoneNumber: '770000020',
        ),
      ];

      final result = PackageFormController.filterCreatableNetworks(
        user: user,
        networks: networks,
      );

      expect(result, isEmpty);
    });
  });
}
