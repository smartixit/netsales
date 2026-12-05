import 'package:netsales/features/sms_settings/domain/entities/sms_gateway_settings_update_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_message_preference.dart';

class SmsNetworkSettingsUpdateEntity {
  const SmsNetworkSettingsUpdateEntity.networkEnabled(bool enabled)
    : isEnabled = enabled,
      messagePreference = null,
      messagePreferenceEnabled = null,
      gateway = null;

  const SmsNetworkSettingsUpdateEntity.messagePreference({
    required SmsMessagePreference preference,
    required bool enabled,
  }) : isEnabled = null,
       messagePreference = preference,
       messagePreferenceEnabled = enabled,
       gateway = null;

  const SmsNetworkSettingsUpdateEntity.gateway(
    SmsGatewaySettingsUpdateEntity value,
  ) : isEnabled = null,
       messagePreference = null,
       messagePreferenceEnabled = null,
       gateway = value;

  final bool? isEnabled;
  final SmsMessagePreference? messagePreference;
  final bool? messagePreferenceEnabled;
  final SmsGatewaySettingsUpdateEntity? gateway;
}
