import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_settings_overview_entity.dart';

abstract class SmsSettingsRemoteDataSource {
  Future<SmsSettingsOverviewEntity> getOverview();
  Future<void> updateProviderGlobal(bool enabled);
  Future<SmsNetworkSettingsEntity> getNetworkSettings(int networkId);
  Future<SmsNetworkSettingsEntity> updateNetworkSettings(
    int networkId,
    Map<String, dynamic> changes,
  );
  Future<void> testGateway(int networkId, String phoneNumber);
}
