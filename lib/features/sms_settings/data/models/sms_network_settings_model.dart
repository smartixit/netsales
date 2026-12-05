import 'package:netsales/features/sms_settings/domain/entities/sms_effective_gateway_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_gateway_settings_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_message_preference.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_entity.dart';

/// Maps the exact network settings payload returned by
/// NetworkSmsSettingService::getByNetworkId and updateForNetwork.
class SmsNetworkSettingsModel extends SmsNetworkSettingsEntity {
  const SmsNetworkSettingsModel({
    required super.networkId,
    required super.networkName,
    required super.status,
    required super.isNetworkActive,
    required super.platformSmsEnabled,
    required super.effectiveEnabled,
    required super.isEnabled,
    required super.useCustomGateway,
    required super.messageTypes,
    required super.customGateway,
    super.effectiveGateway,
  });

  factory SmsNetworkSettingsModel.fromJson(Map<String, dynamic> json) {
    final rawCustomGateway = json['custom_gateway'];
    final customGateway = rawCustomGateway is Map
        ? Map<String, dynamic>.from(rawCustomGateway)
        : const <String, dynamic>{};
    final rawEffectiveGateway = json['effective_gateway'];
    final effectiveGateway = rawEffectiveGateway is Map
        ? Map<String, dynamic>.from(rawEffectiveGateway)
        : null;
    final status = json['status']?.toString() ?? '';

    return SmsNetworkSettingsModel(
      networkId: _asInt(json['network_id']),
      networkName: json['name']?.toString() ?? '',
      status: status,
      isNetworkActive: status.toUpperCase() == 'ACTIVE',
      platformSmsEnabled: json['platform_sms_enabled'] == true,
      effectiveEnabled: json['effective_enabled'] == true,
      isEnabled: json['is_enabled'] == true,
      useCustomGateway: json['use_custom_gateway'] == true,
      messageTypes: {
        SmsMessagePreference.receipt: json['notify_receipt'] == true,
        SmsMessagePreference.payment: json['notify_payment'] == true,
        SmsMessagePreference.posWithdraw:
            json['notify_pos_withdraw'] == true,
        SmsMessagePreference.expense: json['notify_expense'] == true,
        SmsMessagePreference.saleInvoice:
            json['notify_sale_invoice'] == true,
        SmsMessagePreference.voucherRequest:
            json['notify_voucher_request'] == true,
        SmsMessagePreference.lowBalance:
            json['notify_low_balance'] == true,
        SmsMessagePreference.dailySummary:
            json['notify_daily_summary'] == true,
        SmsMessagePreference.monthlySummary:
            json['notify_monthly_summary'] == true,
      },
      customGateway: SmsGatewaySettingsEntity(
        serverType: customGateway['server_type']?.toString() ?? 'cloud',
        baseUrl: customGateway['base_url']?.toString() ?? '',
        authType: customGateway['auth_type']?.toString() ?? 'bearer',
        hasApiToken: customGateway['has_api_token'] == true,
        hasRefreshToken: customGateway['has_refresh_token'] == true,
        username: customGateway['username']?.toString(),
        hasPassword: customGateway['has_password'] == true,
        deviceId: customGateway['device_id']?.toString(),
        simNumber: _asInt(customGateway['sim_number'], fallback: 1),
        skipPhoneValidation: customGateway['skip_phone_validation'] == true,
        deviceActiveWithin:
            _asInt(customGateway['device_active_within'], fallback: 0),
      ),
      effectiveGateway: effectiveGateway == null
          ? null
          : SmsEffectiveGatewayEntity(
              serverType:
                  effectiveGateway['server_type']?.toString() ?? 'cloud',
              baseUrl: effectiveGateway['base_url']?.toString() ?? '',
              authType: effectiveGateway['auth_type']?.toString() ?? 'bearer',
              deviceId: effectiveGateway['device_id']?.toString(),
              simNumber:
                  _asInt(effectiveGateway['sim_number'], fallback: 1),
              isCustom: effectiveGateway['is_custom'] == true,
            ),
    );
  }

  static int _asInt(dynamic value, {int fallback = 0}) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }
}
