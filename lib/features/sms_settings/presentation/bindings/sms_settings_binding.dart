import 'package:get/get.dart';
import 'package:netsales/core/di/register_lazy_if_absent.dart';
import 'package:netsales/core/services/api_service.dart';
import 'package:netsales/features/sms_settings/data/datasources/sms_settings_remote_data_source.dart';
import 'package:netsales/features/sms_settings/data/datasources/sms_settings_remote_data_source_impl.dart';
import 'package:netsales/features/sms_settings/data/repositories/sms_settings_repository_impl.dart';
import 'package:netsales/features/sms_settings/domain/repositories/sms_settings_repository.dart';
import 'package:netsales/features/sms_settings/domain/usecases/get_sms_settings_overview_use_case.dart';
import 'package:netsales/features/sms_settings/domain/usecases/update_sms_network_settings_use_case.dart';
import 'package:netsales/features/sms_settings/domain/usecases/update_sms_provider_global_use_case.dart';
import 'package:netsales/features/sms_settings/presentation/controllers/sms_settings_controller.dart';

class SmsSettingsBinding extends Bindings {
  @override
  void dependencies() {
    registerLazyIfAbsent<SmsSettingsRemoteDataSource>(
      () => SmsSettingsRemoteDataSourceImpl(ApiService.instance),
      fenix: true,
    );
    registerLazyIfAbsent<SmsSettingsRepository>(
      () => SmsSettingsRepositoryImpl(Get.find<SmsSettingsRemoteDataSource>()),
      fenix: true,
    );
    registerLazyIfAbsent<GetSmsSettingsOverviewUseCase>(
      () => GetSmsSettingsOverviewUseCase(Get.find<SmsSettingsRepository>()),
      fenix: true,
    );
    registerLazyIfAbsent<UpdateSmsProviderGlobalUseCase>(
      () => UpdateSmsProviderGlobalUseCase(Get.find<SmsSettingsRepository>()),
      fenix: true,
    );
    registerLazyIfAbsent<UpdateSmsNetworkSettingsUseCase>(
      () => UpdateSmsNetworkSettingsUseCase(Get.find<SmsSettingsRepository>()),
      fenix: true,
    );
    if (!Get.isRegistered<SmsSettingsController>()) {
      Get.lazyPut<SmsSettingsController>(
        () => SmsSettingsController(
          getOverviewUseCase: Get.find<GetSmsSettingsOverviewUseCase>(),
          updateProviderGlobalUseCase:
              Get.find<UpdateSmsProviderGlobalUseCase>(),
          updateNetworkSettingsUseCase:
              Get.find<UpdateSmsNetworkSettingsUseCase>(),
        ),
      );
    }
  }
}
