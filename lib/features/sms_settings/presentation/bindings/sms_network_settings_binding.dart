import 'package:get/get.dart';
import 'package:netsales/core/di/register_lazy_if_absent.dart';
import 'package:netsales/features/sms_settings/domain/usecases/get_sms_network_settings_use_case.dart';
import 'package:netsales/features/sms_settings/domain/usecases/test_sms_network_gateway_use_case.dart';
import 'package:netsales/features/sms_settings/domain/usecases/update_sms_network_settings_use_case.dart';
import 'package:netsales/features/sms_settings/presentation/controllers/sms_network_settings_controller.dart';
import 'package:netsales/features/sms_settings/presentation/bindings/sms_settings_binding.dart';

class SmsNetworkSettingsBinding extends Bindings {
  @override
  void dependencies() {
    SmsSettingsBinding().dependencies();
    registerLazyIfAbsent<GetSmsNetworkSettingsUseCase>(
      () => GetSmsNetworkSettingsUseCase(Get.find()),
      fenix: true,
    );
    registerLazyIfAbsent<TestSmsNetworkGatewayUseCase>(
      () => TestSmsNetworkGatewayUseCase(Get.find()),
      fenix: true,
    );
    registerLazyIfAbsent<SmsNetworkSettingsController>(
      tag: Get.parameters['id'],
      () => SmsNetworkSettingsController(
        networkId: int.tryParse(Get.parameters['id'] ?? '') ?? 0,
        getSettingsUseCase: Get.find<GetSmsNetworkSettingsUseCase>(),
        updateSettingsUseCase: Get.find<UpdateSmsNetworkSettingsUseCase>(),
        testGatewayUseCase: Get.find<TestSmsNetworkGatewayUseCase>(),
      ),
    );
  }
}
