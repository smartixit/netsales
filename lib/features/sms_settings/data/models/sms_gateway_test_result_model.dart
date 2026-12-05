import 'package:netsales/features/sms_settings/domain/entities/sms_gateway_test_result_entity.dart';

class SmsGatewayTestResultModel extends SmsGatewayTestResultEntity {
  const SmsGatewayTestResultModel({
    required super.networkId,
    required super.phoneNumber,
    required super.sent,
    required super.message,
  });

  factory SmsGatewayTestResultModel.fromJson(
    Map<String, dynamic> json, {
    required String responseMessage,
  }) {
    final rawNetworkId = json['network_id'];
    return SmsGatewayTestResultModel(
      networkId: rawNetworkId is num
          ? rawNetworkId.toInt()
          : (int.tryParse(rawNetworkId?.toString() ?? '') ?? 0),
      phoneNumber: json['phone_number']?.toString() ?? '',
      sent: json['sent'] == true,
      message: responseMessage,
    );
  }
}
