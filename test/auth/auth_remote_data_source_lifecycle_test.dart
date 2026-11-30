import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/core/bindings/initial_binding.dart';
import 'package:netsales/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:netsales/features/auth/presentation/bindings/login_binding.dart';
import 'package:netsales/features/commercial/presentation/bindings/commercial_binding.dart';
import 'package:netsales/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:netsales/features/profile/presentation/bindings/profile_binding.dart';
import 'package:netsales/features/workspace/presentation/bindings/workspace_entity_picker_binding.dart';
import 'package:netsales/features/workspace/presentation/controllers/workspace_entity_picker_controller.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
  });

  tearDown(() {
    Get.reset();
    Get.testMode = false;
  });

  test(
    'auth remote data source survives login route dependency disposal',
    () async {
      InitialBinding().dependencies();
      LoginBinding().dependencies();

      final firstInstance = Get.find<AuthRemoteDataSource>();
      expect(firstInstance, isA<AuthRemoteDataSource>());

      await Get.delete<AuthRemoteDataSource>();

      final recreatedInstance = Get.find<AuthRemoteDataSource>();
      expect(recreatedInstance, isA<AuthRemoteDataSource>());
      expect(recreatedInstance, isNot(same(firstInstance)));
    },
  );

  test(
    'profile and entity picker resolve dependencies after relogin',
    () async {
      InitialBinding().dependencies();
      LoginBinding().dependencies();

      await Get.delete<AuthRemoteDataSource>();

      ProfileBinding().dependencies();
      CommercialBinding().dependencies();
      WorkspaceEntityPickerBinding().dependencies();

      expect(
        Get.find<ProfileRemoteDataSource>(),
        isA<ProfileRemoteDataSource>(),
      );
      expect(
        Get.find<WorkspaceEntityPickerController>(),
        isA<WorkspaceEntityPickerController>(),
      );
    },
  );
}
