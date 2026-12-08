class SmsGatewaySettingsUpdateEntity {
  const SmsGatewaySettingsUpdateEntity({
    this.baseUrl,
    this.username,
    this.password,
    this.deviceId,
    this.simNumber,
    this.skipPhoneValidation,
    this.deviceActiveWithin,
  });

  final String? baseUrl;
  final String? username;
  final String? password;
  final String? deviceId;
  final int? simNumber;
  final bool? skipPhoneValidation;
  final int? deviceActiveWithin;
}
