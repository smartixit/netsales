import 'package:netsales/features/sms_settings/domain/entities/sms_gateway_settings_update_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_message_preference.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_update_entity.dart';

/// Converts typed domain changes into the exact UpdateNetworkSmsSettingRequest keys.
class UpdateSmsNetworkSettingsRequestModel {
  const UpdateSmsNetworkSettingsRequestModel(this.change);

  final SmsNetworkSettingsUpdateEntity change;

  Map<String, dynamic> toJson() {
    final payload = <String, dynamic>{};
    if (change.isEnabled != null) {
      payload['is_enabled'] = change.isEnabled;
    }

    final preference = change.messagePreference;
    final preferenceEnabled = change.messagePreferenceEnabled;
    if (preference != null && preferenceEnabled != null) {
      payload[_messagePreferenceKey(preference)] = preferenceEnabled;
    }

    final gateway = change.gateway;
    if (gateway != null) {
      _appendGatewayFields(payload, gateway);
    }

    if (payload.isEmpty) {
      throw ArgumentError.value(change, 'change', 'SMS settings update is empty.');
    }

    return payload;
  }

  void _appendGatewayFields(
    Map<String, dynamic> payload,
    SmsGatewaySettingsUpdateEntity gateway,
  ) {
    _addIfNotNull(payload, 'server_type', gateway.serverType);
    _addIfNotNull(payload, 'base_url', gateway.baseUrl);
    _addIfNotNull(payload, 'auth_type', gateway.authType);
    _addIfNotBlank(payload, 'api_token', gateway.apiToken);
    _addIfNotBlank(payload, 'refresh_token', gateway.refreshToken);
    _addIfNotNull(payload, 'username', gateway.username);
    _addIfNotBlank(payload, 'password', gateway.password);
    _addIfNotNull(payload, 'device_id', gateway.deviceId);
    _addIfNotNull(payload, 'sim_number', gateway.simNumber);
    _addIfNotNull(
      payload,
      'skip_phone_validation',
      gateway.skipPhoneValidation,
    );
    _addIfNotNull(
      payload,
      'device_active_within',
      gateway.deviceActiveWithin,
    );
  }

  void _addIfNotNull(
    Map<String, dynamic> payload,
    String key,
    Object? value,
  ) {
    if (value != null) payload[key] = value;
  }

  void _addIfNotBlank(
    Map<String, dynamic> payload,
    String key,
    String? value,
  ) {
    final normalized = value?.trim();
    if (normalized != null && normalized.isNotEmpty) {
      payload[key] = normalized;
    }
  }

  String _messagePreferenceKey(SmsMessagePreference preference) {
    return switch (preference) {
      SmsMessagePreference.receipt => 'notify_receipt',
      SmsMessagePreference.payment => 'notify_payment',
      SmsMessagePreference.posWithdraw => 'notify_pos_withdraw',
      SmsMessagePreference.expense => 'notify_expense',
      SmsMessagePreference.saleInvoice => 'notify_sale_invoice',
      SmsMessagePreference.voucherRequest => 'notify_voucher_request',
      SmsMessagePreference.lowBalance => 'notify_low_balance',
      SmsMessagePreference.dailySummary => 'notify_daily_summary',
      SmsMessagePreference.monthlySummary => 'notify_monthly_summary',
    };
  }
}
