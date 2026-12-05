import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/features/sms_settings/data/datasources/sms_settings_remote_data_source.dart';
import 'package:netsales/features/sms_settings/domain/repositories/sms_settings_repository.dart';
import 'package:netsales/features/sms_settings/domain/usecases/get_sms_settings_overview_use_case.dart';
import 'package:netsales/features/sms_settings/presentation/bindings/sms_network_settings_binding.dart';
import 'package:netsales/features/sms_settings/presentation/bindings/sms_settings_binding.dart';
import 'package:netsales/features/sms_settings/presentation/controllers/sms_network_settings_controller.dart';
import 'package:netsales/features/sms_settings/presentation/controllers/sms_settings_controller.dart';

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
    'SMS bindings can be invoked repeatedly without duplicate factories',
    () {
      SmsSettingsBinding().dependencies();
      SmsNetworkSettingsBinding().dependencies();
      SmsNetworkSettingsBinding().dependencies();

      expect(Get.isPrepared<SmsSettingsController>(), isTrue);
      expect(Get.isPrepared<SmsNetworkSettingsController>(), isTrue);
      expect(Get.isPrepared<SmsSettingsRepository>(), isTrue);
      expect(Get.isPrepared<GetSmsSettingsOverviewUseCase>(), isTrue);
    },
  );

  test(
    'SMS settings data source and use case factories survive instance deletion',
    () async {
      SmsSettingsBinding().dependencies();

      expect(
        Get.find<SmsSettingsRemoteDataSource>(),
        isA<SmsSettingsRemoteDataSource>(),
      );
      expect(await Get.delete<SmsSettingsRemoteDataSource>(), isTrue);
      expect(
        Get.find<SmsSettingsRemoteDataSource>(),
        isA<SmsSettingsRemoteDataSource>(),
      );

      expect(
        Get.find<GetSmsSettingsOverviewUseCase>(),
        isA<GetSmsSettingsOverviewUseCase>(),
      );
      expect(await Get.delete<GetSmsSettingsOverviewUseCase>(), isTrue);
      expect(
        Get.find<GetSmsSettingsOverviewUseCase>(),
        isA<GetSmsSettingsOverviewUseCase>(),
      );
    },
  );
}
