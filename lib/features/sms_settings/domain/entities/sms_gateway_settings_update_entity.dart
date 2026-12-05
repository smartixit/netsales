class SmsGatewaySettingsUpdateEntity {
  const SmsGatewaySettingsUpdateEntity({
    this.serverType,
    this.baseUrl,
    this.authType,
    this.apiToken,
    this.refreshToken,
    this.username,
    this.password,
    this.deviceId,
    this.simNumber,
    this.skipPhoneValidation,
    this.deviceActiveWithin,
  });

  final String? serverType;
  final String? baseUrl;
  final String? authType;
  final String? apiToken;
  final String? refreshToken;
  final String? username;
  final String? password;
  final String? deviceId;
  final int? simNumber;
  final bool? skipPhoneValidation;
  final int? deviceActiveWithin;
}
