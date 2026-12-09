import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/enums/role_scope.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/domain/repositories/commercial_repository.dart';
import 'package:netsales/features/commercial/domain/usecases/delete_network_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/delete_pos_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_network_details_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_pos_details_use_case.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_details_controller.dart';
import 'package:netsales/features/commercial/presentation/controllers/pos_details_controller.dart';

class _DetailsRepository implements CommercialRepository {
  NetworkEntity? network;
  PosEntity? pos;
  Object? networkFailure;
  Object? posFailure;

  @override
  Future<NetworkEntity> getNetworkDetails(int networkId) async {
    final failure = networkFailure;
    if (failure != null) throw failure;
    return network!;
  }

  @override
  Future<PosEntity> getPosDetails(int posId) async {
    final failure = posFailure;
    if (failure != null) throw failure;
    return pos!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('NetworkDetailsController', () {
    late _DetailsRepository repository;
    late NetworkDetailsController controller;

    setUp(() {
      repository = _DetailsRepository()
        ..network = const NetworkEntity(
          networkId: 12,
          ownerId: 4,
          networkName: 'الشبكة الاختبارية',
          networkPhoneNumber: '771234567',
        );
      controller = NetworkDetailsController(
        GetNetworkDetailsUseCase(repository),
        DeleteNetworkUseCase(repository),
      )..networkId = 12;
    });

    tearDown(() => controller.onClose());

    test(
      'hides network mutations for every non-active status even with role grants',
      () async {
        PermissionService.to.setWorkspaceContext(
          scope: RoleScope.network,
          tenantId: 12,
          roleKey: 'NETWORK_OWNER',
          permissions: [
            AppPermissions.networksEdit,
            AppPermissions.networksDelete,
          ],
        );
        addTearDown(PermissionService.to.clearWorkspaceContext);

        for (final status in [
          'PENDING',
          'INACTIVE',
          'REJECTED',
          'BANNED',
        ]) {
          repository.network = NetworkEntity(
            networkId: 12,
            ownerId: 4,
            networkName: 'الشبكة الاختبارية',
            networkPhoneNumber: '771234567',
            status: status,
          );
          await controller.load();

          expect(
            controller.canEdit,
            isFalse,
            reason: 'A $status network cannot expose the edit action.',
          );
          expect(
            controller.canDelete,
            isFalse,
            reason: 'A $status network cannot expose the delete action.',
          );
        }
      },
    );

    test('exposes network mutations only with active status and permissions', () async {
      PermissionService.to.setWorkspaceContext(
        scope: RoleScope.network,
        tenantId: 12,
        roleKey: 'NETWORK_OWNER',
        permissions: [
          AppPermissions.networksEdit,
          AppPermissions.networksDelete,
        ],
      );
      addTearDown(PermissionService.to.clearWorkspaceContext);

      repository.network = const NetworkEntity(
        networkId: 12,
        ownerId: 4,
        networkName: 'الشبكة الاختبارية',
        networkPhoneNumber: '771234567',
        status: 'ACTIVE',
      );
      await controller.load();

      expect(controller.canEdit, isTrue);
      expect(controller.canDelete, isTrue);
    });

    test('hides network mutations when an active network has no granted permissions', () async {
      PermissionService.to.setWorkspaceContext(
        scope: RoleScope.network,
        tenantId: 12,
        roleKey: 'NETWORK_OWNER',
        permissions: const [],
      );
      addTearDown(PermissionService.to.clearWorkspaceContext);

      repository.network = const NetworkEntity(
        networkId: 12,
        ownerId: 4,
        networkName: 'الشبكة الاختبارية',
        networkPhoneNumber: '771234567',
        status: 'ACTIVE',
      );
      await controller.load();

      expect(controller.canEdit, isFalse);
      expect(controller.canDelete, isFalse);
    });

    test('keeps loaded details visible when refresh fails', () async {
      await controller.load();
      final loadedNetwork = controller.network.value;
      expect(loadedNetwork, isNotNull);

      repository.networkFailure = AppException('تعذر تحديث بيانات الشبكة');
      await controller.load();

      expect(controller.network.value, same(loadedNetwork));
      expect(controller.errorMessage.value, 'تعذر تحديث بيانات الشبكة');
      expect(controller.isLoading.value, isFalse);
    });

    test(
      'normalizes blank contact data without enabling copy actions',
      () async {
        repository.network = const NetworkEntity(
          networkId: 12,
          ownerId: 4,
          networkName: 'الشبكة الاختبارية',
          networkPhoneNumber: ' ',
          networkEmail: '  ',
        );
        await controller.load();

        expect(controller.network.value?.hasPhoneNumber, isFalse);
        expect(controller.network.value?.hasEmail, isFalse);
        expect(controller.network.value?.displayEmail, 'غير محدد');
      },
    );
  });

  group('PosDetailsController', () {
    late _DetailsRepository repository;
    late PosDetailsController controller;

    setUp(() {
      repository = _DetailsRepository()
        ..pos = const PosEntity(
          posId: 8,
          ownerId: 2,
          posUuid: 'POS-0008',
          posName: 'نقطة البيع الاختبارية',
          posPhoneNumber: '772345678',
        );
      controller = PosDetailsController(
        GetPosDetailsUseCase(repository),
        DeletePosUseCase(repository),
      )..posId = 8;
    });

    tearDown(() => controller.onClose());

    test('keeps loaded details visible when refresh fails', () async {
      await controller.load();
      final loadedPos = controller.pos.value;
      expect(loadedPos, isNotNull);

      repository.posFailure = AppException('تعذر تحديث بيانات نقطة البيع');
      await controller.load();

      expect(controller.pos.value, same(loadedPos));
      expect(controller.errorMessage.value, 'تعذر تحديث بيانات نقطة البيع');
      expect(controller.isLoading.value, isFalse);
    });

    test(
      'normalizes blank contact data without enabling copy actions',
      () async {
        repository.pos = const PosEntity(
          posId: 8,
          ownerId: 2,
          posUuid: 'POS-0008',
          posName: 'نقطة البيع الاختبارية',
          posPhoneNumber: ' ',
          posEmail: '  ',
        );
        await controller.load();

        expect(controller.pos.value?.hasPhoneNumber, isFalse);
        expect(controller.pos.value?.hasEmail, isFalse);
        expect(controller.pos.value?.displayEmail, 'غير محدد');
      },
    );
  });
}
