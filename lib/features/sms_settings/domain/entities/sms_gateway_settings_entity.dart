class SmsGatewaySettingsEntity {
  const SmsGatewaySettingsEntity({
    required this.serverType,
    required this.baseUrl,
    required this.authType,
    required this.hasApiToken,
    required this.hasRefreshToken,
    required this.username,
    required this.hasPassword,
    required this.deviceId,
    required this.simNumber,
    required this.skipPhoneValidation,
    required this.deviceActiveWithin,
  });

  final String serverType;
  final String baseUrl;
  final String authType;
  final bool hasApiToken;
  final bool hasRefreshToken;
  final String? username;
  final bool hasPassword;
  final String? deviceId;
  final int simNumber;
  final bool skipPhoneValidation;
  final int deviceActiveWithin;
}
