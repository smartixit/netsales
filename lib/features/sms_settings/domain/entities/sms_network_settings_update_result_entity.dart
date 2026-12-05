import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_entity.dart';

class SmsNetworkSettingsUpdateResultEntity {
  const SmsNetworkSettingsUpdateResultEntity({
    required this.settings,
    required this.message,
  });

  final SmsNetworkSettingsEntity settings;
  final String message;
}
