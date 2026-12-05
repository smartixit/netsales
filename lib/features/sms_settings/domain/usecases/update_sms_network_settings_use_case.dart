import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_update_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_update_result_entity.dart';
import 'package:netsales/features/sms_settings/domain/repositories/sms_settings_repository.dart';

class UpdateSmsNetworkSettingsUseCase {
  const UpdateSmsNetworkSettingsUseCase(this._repository);

  final SmsSettingsRepository _repository;

  Future<SmsNetworkSettingsUpdateResultEntity> call(
    int networkId,
    SmsNetworkSettingsUpdateEntity update,
  ) => _repository.updateNetworkSettings(networkId, update);
}
