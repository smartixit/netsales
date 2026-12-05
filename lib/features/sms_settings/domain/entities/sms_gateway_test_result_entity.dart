class SmsGatewayTestResultEntity {
  const SmsGatewayTestResultEntity({
    required this.networkId,
    required this.phoneNumber,
    required this.sent,
    required this.message,
  });

  final int networkId;
  final String phoneNumber;
  final bool sent;
  final String message;
}
