import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_entity.dart';
import 'package:netsales/features/sms_settings/domain/repositories/sms_settings_repository.dart';

class UpdateSmsNetworkSettingsUseCase {
  const UpdateSmsNetworkSettingsUseCase(this._repository);
  final SmsSettingsRepository _repository;

  Future<SmsNetworkSettingsEntity> call(
    int networkId,
    Map<String, dynamic> changes,
  ) => _repository.updateNetworkSettings(networkId, changes);
}
