import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/sms_settings/data/models/sms_gateway_test_result_model.dart';
import 'package:netsales/features/sms_settings/data/models/sms_network_settings_model.dart';
import 'package:netsales/features/sms_settings/data/models/sms_provider_global_update_model.dart';
import 'package:netsales/features/sms_settings/data/models/sms_settings_overview_model.dart';
import 'package:netsales/features/sms_settings/data/models/test_sms_network_gateway_request_model.dart';
import 'package:netsales/features/sms_settings/data/models/update_sms_network_settings_request_model.dart';
import 'package:netsales/features/sms_settings/data/models/update_sms_provider_global_request_model.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_gateway_settings_update_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_message_preference.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_update_entity.dart';

void main() {
  group('SMS API response models', () {
    test('maps the exact overview envelope and nested network types', () {
      final result = SmsSettingsOverviewModel.fromJson({
        'platform': {'sms_enabled': true},
        'provider': {'enabled': true},
        'networks': [
          {
            'network_id': 12,
            'name': 'شبكة الاختبار',
            'status': 'ACTIVE',
            'is_enabled': true,
            'has_enabled_types': true,
            'effective_enabled': true,
            'use_custom_gateway': false,
            'types': {
              'notify_receipt': true,
              'notify_payment': false,
              'notify_pos_withdraw': true,
              'notify_expense': false,
              'notify_sale_invoice': true,
              'notify_voucher_request': false,
              'notify_low_balance': true,
              'notify_daily_summary': false,
              'notify_monthly_summary': true,
            },
          },
        ],
      });

      expect(result.platformSmsEnabled, isTrue);
      expect(result.providerEnabled, isTrue);
      expect(result.networks, hasLength(1));
      final network = result.networks.single;
      expect(network.networkId, 12);
      expect(network.name, 'شبكة الاختبار');
      expect(network.isActive, isTrue);
      expect(network.hasEnabledTypes, isTrue);
      expect(network.messageTypes[SmsMessagePreference.receipt], isTrue);
      expect(network.messageTypes[SmsMessagePreference.expense], isFalse);
      expect(network.messageTypes[SmsMessagePreference.monthlySummary], isTrue);
    });

    test(
      'maps custom_gateway and flattened notify fields from network details',
      () {
        final result = SmsNetworkSettingsModel.fromJson({
          'network_id': 12,
          'name': 'شبكة الاختبار',
          'status': 'ACTIVE',
          'platform_sms_enabled': true,
          'effective_enabled': true,
          'is_enabled': true,
          'notify_receipt': true,
          'notify_payment': false,
          'notify_pos_withdraw': true,
          'notify_expense': false,
          'notify_sale_invoice': true,
          'notify_voucher_request': false,
          'notify_low_balance': true,
          'notify_daily_summary': false,
          'notify_monthly_summary': true,
          'use_custom_gateway': true,
          'custom_gateway': {
            'server_type': 'cloud',
            'base_url': 'https://gateway.example',
            'auth_type': 'bearer',
            'has_api_token': true,
            'has_refresh_token': false,
            'username': 'gateway-user',
            'has_password': false,
            'device_id': 'device-12',
            'sim_number': 2,
            'skip_phone_validation': true,
            'device_active_within': 30,
          },
          'effective_gateway': {
            'server_type': 'cloud',
            'base_url': 'https://gateway.example',
            'auth_type': 'bearer',
            'device_id': 'device-12',
            'sim_number': 2,
            'is_custom': true,
          },
        });

        expect(result.networkId, 12);
        expect(result.networkName, 'شبكة الاختبار');
        expect(result.isNetworkActive, isTrue);
        expect(result.platformSmsEnabled, isTrue);
        expect(result.messageTypes[SmsMessagePreference.receipt], isTrue);
        expect(result.messageTypes[SmsMessagePreference.expense], isFalse);
        expect(result.customGateway.baseUrl, 'https://gateway.example');
        expect(result.customGateway.hasApiToken, isTrue);
        expect(result.customGateway.hasRefreshToken, isFalse);
        expect(result.customGateway.deviceId, 'device-12');
        expect(result.customGateway.simNumber, 2);
        expect(result.customGateway.skipPhoneValidation, isTrue);
        expect(result.customGateway.deviceActiveWithin, 30);
        expect(result.effectiveGateway?.isCustom, isTrue);
      },
    );

    test('maps exact provider-global response keys', () {
      final result = SmsProviderGlobalUpdateModel.fromJson({
        'enabled': false,
        'updated_networks': 4,
      });

      expect(result.enabled, isFalse);
      expect(result.updatedNetworks, 4);
    });

    test('maps exact test-gateway response keys', () {
      final result = SmsGatewayTestResultModel.fromJson({
        'network_id': 12,
        'phone_number': '777123456',
        'sent': true,
      });

      expect(result.networkId, 12);
      expect(result.phoneNumber, '777123456');
      expect(result.sent, isTrue);
    });
  });

  group('SMS API request models', () {
    test('uses enabled for provider-wide updates', () {
      expect(
        const UpdateSmsProviderGlobalRequestModel(enabled: true).toJson(),
        {'enabled': true},
      );
    });

    test('uses phone_number for gateway test requests', () {
      expect(
        const TestSmsNetworkGatewayRequestModel(phoneNumber: '777123456')
            .toJson(),
        {'phone_number': '777123456'},
      );
    });

    test('maps typed message preferences to the API notify_* keys', () {
      final request = UpdateSmsNetworkSettingsRequestModel(
        const SmsNetworkSettingsUpdateEntity.messagePreference(
          preference: SmsMessagePreference.expense,
          enabled: false,
        ),
      );

      expect(request.toJson(), {'notify_expense': false});
    });

    test('maps typed network switch updates to is_enabled', () {
      final request = UpdateSmsNetworkSettingsRequestModel(
        const SmsNetworkSettingsUpdateEntity.networkEnabled(false),
      );

      expect(request.toJson(), {'is_enabled': false});
    });

    test('maps gateway changes to supported API fields only', () {
      final request = UpdateSmsNetworkSettingsRequestModel(
        const SmsNetworkSettingsUpdateEntity.gateway(
          SmsGatewaySettingsUpdateEntity(
            baseUrl: 'https://gateway.example',
            username: 'gateway-user',
            password: 'secret',
            deviceId: 'device-12',
            simNumber: 2,
            skipPhoneValidation: false,
            deviceActiveWithin: 0,
          ),
        ),
      );

      expect(request.toJson(), {
        'base_url': 'https://gateway.example',
        'username': 'gateway-user',
        'password': 'secret',
        'device_id': 'device-12',
        'sim_number': 2,
        'skip_phone_validation': false,
        'device_active_within': 0,
      });
      expect(request.toJson().containsKey('use_custom_gateway'), isFalse);
      expect(request.toJson().containsKey('api_token'), isFalse);
      expect(request.toJson().containsKey('refresh_token'), isFalse);
      expect(request.toJson().containsKey('auth_type'), isFalse);
    });
  });
}
