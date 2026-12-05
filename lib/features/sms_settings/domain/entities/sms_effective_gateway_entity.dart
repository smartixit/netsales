class SmsEffectiveGatewayEntity {
  const SmsEffectiveGatewayEntity({
    required this.serverType,
    required this.baseUrl,
    required this.authType,
    required this.deviceId,
    required this.simNumber,
    required this.isCustom,
  });

  final String serverType;
  final String baseUrl;
  final String authType;
  final String? deviceId;
  final int simNumber;
  final bool isCustom;
}
