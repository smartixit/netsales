import 'package:netsales/features/sms_settings/data/datasources/sms_settings_remote_data_source.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_settings_overview_entity.dart';
import 'package:netsales/features/sms_settings/domain/repositories/sms_settings_repository.dart';

class SmsSettingsRepositoryImpl implements SmsSettingsRepository {
  SmsSettingsRepositoryImpl(this._remoteDataSource);

  final SmsSettingsRemoteDataSource _remoteDataSource;

  @override
  Future<SmsSettingsOverviewEntity> getOverview() =>
      _remoteDataSource.getOverview();

  @override
  Future<void> updateProviderGlobal(bool enabled) =>
      _remoteDataSource.updateProviderGlobal(enabled);

  @override
  Future<SmsNetworkSettingsEntity> getNetworkSettings(int networkId) =>
      _remoteDataSource.getNetworkSettings(networkId);

  @override
  Future<SmsNetworkSettingsEntity> updateNetworkSettings(
    int networkId,
    Map<String, dynamic> changes,
  ) => _remoteDataSource.updateNetworkSettings(networkId, changes);

  @override
  Future<void> testGateway(int networkId, String phoneNumber) =>
      _remoteDataSource.testGateway(networkId, phoneNumber);
}
