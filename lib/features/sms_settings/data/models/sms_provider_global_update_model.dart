class SmsProviderGlobalUpdateModel {
  const SmsProviderGlobalUpdateModel({
    required this.enabled,
    required this.updatedNetworks,
  });

  final bool enabled;
  final int updatedNetworks;

  factory SmsProviderGlobalUpdateModel.fromJson(Map<String, dynamic> json) {
    final rawCount = json['updated_networks'];
    return SmsProviderGlobalUpdateModel(
      enabled: json['enabled'] == true,
      updatedNetworks: rawCount is num
          ? rawCount.toInt()
          : (int.tryParse(rawCount?.toString() ?? '') ?? 0),
    );
  }
}
