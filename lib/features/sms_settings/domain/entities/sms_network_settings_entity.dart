class SmsNetworkSettingsEntity {
  const SmsNetworkSettingsEntity({
    required this.networkId,
    required this.networkName,
    required this.isNetworkActive,
    required this.platformSmsEnabled,
    required this.effectiveEnabled,
    required this.isEnabled,
    required this.useCustomGateway,
    required this.messageTypes,
    required this.gateway,
    this.effectiveGateway,
  });

  final int networkId;
  final String networkName;
  final bool isNetworkActive;
  final bool platformSmsEnabled;
  final bool effectiveEnabled;
  final bool isEnabled;
  final bool useCustomGateway;
  final Map<String, bool> messageTypes;
  final Map<String, dynamic> gateway;
  final Map<String, dynamic>? effectiveGateway;

  factory SmsNetworkSettingsEntity.fromJson(Map<String, dynamic> json) {
    final customGateway = json['custom_gateway'] is Map
        ? Map<String, dynamic>.from(json['custom_gateway'] as Map)
        : <String, dynamic>{};
    final effectiveGateway = json['effective_gateway'] is Map
        ? Map<String, dynamic>.from(json['effective_gateway'] as Map)
        : null;
    const typeKeys = [
      'notify_receipt',
      'notify_payment',
      'notify_pos_withdraw',
      'notify_expense',
      'notify_sale_invoice',
      'notify_voucher_request',
      'notify_low_balance',
      'notify_daily_summary',
      'notify_monthly_summary',
    ];

    return SmsNetworkSettingsEntity(
      networkId: (json['network_id'] as num?)?.toInt() ?? 0,
      networkName: json['name']?.toString() ?? '',
      isNetworkActive: json['status']?.toString().toUpperCase() == 'ACTIVE',
      platformSmsEnabled: json['platform_sms_enabled'] == true,
      effectiveEnabled: json['effective_enabled'] == true,
      isEnabled: json['is_enabled'] == true,
      useCustomGateway: json['use_custom_gateway'] == true,
      messageTypes: {
        for (final key in typeKeys) key: json[key] == true,
      },
      gateway: customGateway,
      effectiveGateway: effectiveGateway,
    );
  }
}