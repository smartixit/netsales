class SmsGatewayEntity {
  SmsGatewayEntity({
    this.serverType,
    this.baseUrl,
    this.authType,
    this.apiToken,
    this.hasApiToken,
    this.username,
    this.hasPassword,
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
  final bool? hasApiToken;
  final String? username;
  final bool? hasPassword;
  final String? password;
  final String? deviceId;
  final int? simNumber;
  final bool? skipPhoneValidation;
  final int? deviceActiveWithin;
}
