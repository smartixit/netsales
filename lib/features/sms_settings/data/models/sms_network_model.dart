import 'package:netsales/features/sms_settings/domain/entities/sms_message_preference.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_entity.dart';

/// Maps the exact network row returned by NetworkSmsSettingService::getOverview.
class SmsNetworkModel extends SmsNetworkEntity {
  const SmsNetworkModel({
    required super.networkId,
    required super.name,
    required super.status,
    required super.isActive,
    required super.isEnabled,
    required super.hasEnabledTypes,
    required super.effectiveEnabled,
    required super.useCustomGateway,
    super.messageTypes,
  });

  factory SmsNetworkModel.fromJson(Map<String, dynamic> json) {
    final rawTypes = json['types'];
    final types = rawTypes is Map
        ? Map<String, dynamic>.from(rawTypes)
        : const <String, dynamic>{};
    final status = json['status']?.toString() ?? '';

    return SmsNetworkModel(
      networkId: _asInt(json['network_id']),
      name: json['name']?.toString() ?? '',
      status: status,
      isActive: status.toUpperCase() == 'ACTIVE',
      isEnabled: json['is_enabled'] == true,
      hasEnabledTypes: json['has_enabled_types'] == true,
      effectiveEnabled: json['effective_enabled'] == true,
      useCustomGateway: json['use_custom_gateway'] == true,
      messageTypes: {
        SmsMessagePreference.receipt: types['notify_receipt'] == true,
        SmsMessagePreference.payment: types['notify_payment'] == true,
        SmsMessagePreference.posWithdraw:
            types['notify_pos_withdraw'] == true,
        SmsMessagePreference.expense: types['notify_expense'] == true,
        SmsMessagePreference.saleInvoice:
            types['notify_sale_invoice'] == true,
        SmsMessagePreference.voucherRequest:
            types['notify_voucher_request'] == true,
        SmsMessagePreference.lowBalance:
            types['notify_low_balance'] == true,
        SmsMessagePreference.dailySummary:
            types['notify_daily_summary'] == true,
        SmsMessagePreference.monthlySummary:
            types['notify_monthly_summary'] == true,
      },
    );
  }

  static int _asInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
