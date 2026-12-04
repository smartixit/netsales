import 'package:netsales/features/sms_settings/domain/entities/sms_settings_overview_entity.dart';
import 'package:netsales/features/sms_settings/domain/repositories/sms_settings_repository.dart';

class GetSmsSettingsOverviewUseCase {
  const GetSmsSettingsOverviewUseCase(this._repository);
  final SmsSettingsRepository _repository;

  Future<SmsSettingsOverviewEntity> call() => _repository.getOverview();
}
