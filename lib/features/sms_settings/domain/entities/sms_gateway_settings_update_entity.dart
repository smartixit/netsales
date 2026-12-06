class SmsGatewaySettingsUpdateEntity {
  const SmsGatewaySettingsUpdateEntity({
    this.baseUrl,
    this.username,
    this.password,
    this.deviceId,
  });

  final String? baseUrl;
  final String? username;
  final String? password;
  final String? deviceId;
}
