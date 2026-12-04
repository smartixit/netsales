class SmsNetworkEntity {
  const SmsNetworkEntity({
    required this.networkId,
    required this.name,
    required this.status,
    required this.isActive,
    required this.isEnabled,
    required this.hasEnabledTypes,
    required this.effectiveEnabled,
    required this.useCustomGateway,
  });

  final int networkId;
  final String name;
  final String status;
  final bool isActive;
  final bool isEnabled;
  final bool hasEnabledTypes;
  final bool effectiveEnabled;
  final bool useCustomGateway;

  factory SmsNetworkEntity.fromJson(Map<String, dynamic> json) {
    return SmsNetworkEntity(
      networkId: (json['network_id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      isActive: json['status']?.toString().toUpperCase() == 'ACTIVE',
      isEnabled: json['is_enabled'] == true,
      hasEnabledTypes: json['has_enabled_types'] == true,
      effectiveEnabled: json['effective_enabled'] == true,
      useCustomGateway: json['use_custom_gateway'] == true,
    );
  }
}
