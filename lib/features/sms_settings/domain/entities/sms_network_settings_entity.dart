import 'package:netsales/features/sms_settings/domain/entities/sms_effective_gateway_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_gateway_settings_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_message_preference.dart';

class SmsNetworkSettingsEntity {
  const SmsNetworkSettingsEntity({
    required this.networkId,
    required this.networkName,
    required this.status,
    required this.isNetworkActive,
    required this.platformSmsEnabled,
    required this.effectiveEnabled,
    required this.isEnabled,
    required this.useCustomGateway,
    required this.messageTypes,
    required this.customGateway,
    this.effectiveGateway,
  });

  final int networkId;
  final String networkName;
  final String status;
  final bool isNetworkActive;
  final bool platformSmsEnabled;
  final bool effectiveEnabled;
  final bool isEnabled;
  final bool useCustomGateway;
  final Map<SmsMessagePreference, bool> messageTypes;
  final SmsGatewaySettingsEntity customGateway;
  final SmsEffectiveGatewayEntity? effectiveGateway;
}
