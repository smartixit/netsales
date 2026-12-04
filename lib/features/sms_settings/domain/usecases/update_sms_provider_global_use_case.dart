import 'package:netsales/features/sms_settings/domain/repositories/sms_settings_repository.dart';

class UpdateSmsProviderGlobalUseCase {
  const UpdateSmsProviderGlobalUseCase(this._repository);
  final SmsSettingsRepository _repository;

  Future<void> call(bool enabled) => _repository.updateProviderGlobal(enabled);
}
