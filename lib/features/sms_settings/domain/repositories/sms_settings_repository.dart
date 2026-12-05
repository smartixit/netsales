import 'package:netsales/features/sms_settings/domain/entities/sms_gateway_test_result_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_update_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_update_result_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_provider_global_update_result_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_settings_overview_entity.dart';

abstract interface class SmsSettingsRepository {
  Future<SmsSettingsOverviewEntity> getOverview();

  Future<SmsProviderGlobalUpdateResultEntity> updateProviderGlobal(
    bool enabled,
  );

  Future<SmsNetworkSettingsEntity> getNetworkSettings(int networkId);

  Future<SmsNetworkSettingsUpdateResultEntity> updateNetworkSettings(
    int networkId,
    SmsNetworkSettingsUpdateEntity update,
  );

  Future<SmsGatewayTestResultEntity> testGateway(
    int networkId,
    String phoneNumber,
  );
}
