import 'package:netsales/features/sms_settings/domain/entities/sms_provider_global_update_result_entity.dart';
import 'package:netsales/features/sms_settings/domain/repositories/sms_settings_repository.dart';

class UpdateSmsProviderGlobalUseCase {
  const UpdateSmsProviderGlobalUseCase(this._repository);

  final SmsSettingsRepository _repository;

  Future<SmsProviderGlobalUpdateResultEntity> call(bool enabled) =>
      _repository.updateProviderGlobal(enabled);
}
