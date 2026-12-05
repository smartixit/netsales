import 'package:netsales/features/sms_settings/domain/entities/sms_message_preference.dart';

class SmsNetworkEntity {
  const SmsNetworkEntity({
    required this.networkId,
    required this.name,
    required this.status,
    required this.isActive,
    required this.isEnabled,
    required this.hasEnabledTypes,
    required this.effectiveEnabled,
    required this.useCustomGateway,
    this.messageTypes = const {},
  });

  final int networkId;
  final String name;
  final String status;
  final bool isActive;
  final bool isEnabled;
  final bool hasEnabledTypes;
  final bool effectiveEnabled;
  final bool useCustomGateway;
  final Map<SmsMessagePreference, bool> messageTypes;
}
