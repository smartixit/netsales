class TestSmsNetworkGatewayRequestModel {
  const TestSmsNetworkGatewayRequestModel({
    required this.phoneNumber,
    this.message,
  });

  final String phoneNumber;
  final String? message;

  Map<String, dynamic> toJson() => {
    'phone_number': phoneNumber,
    if (message != null && message!.trim().isNotEmpty)
      'message': message!.trim(),
  };
}
