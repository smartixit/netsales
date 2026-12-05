class SmsGatewayTestResultModel {
  const SmsGatewayTestResultModel({
    required this.networkId,
    required this.phoneNumber,
    required this.sent,
  });

  final int networkId;
  final String phoneNumber;
  final bool sent;

  factory SmsGatewayTestResultModel.fromJson(Map<String, dynamic> json) {
    final rawNetworkId = json['network_id'];
    return SmsGatewayTestResultModel(
      networkId: rawNetworkId is num
          ? rawNetworkId.toInt()
          : (int.tryParse(rawNetworkId?.toString() ?? '') ?? 0),
      phoneNumber: json['phone_number']?.toString() ?? '',
      sent: json['sent'] == true,
    );
  }
}
