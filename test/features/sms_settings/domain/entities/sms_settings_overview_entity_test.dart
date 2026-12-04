import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_settings_overview_entity.dart';

void main() {
  group('SmsSettingsOverviewEntity', () {
    test(
      'parses platform availability, provider switch and owned networks',
      () {
        final result = SmsSettingsOverviewEntity.fromJson({
          'platform': {'sms_enabled': true},
          'provider': {'enabled': false},
          'networks': [
            {
              'network_id': 12,
              'name': 'شبكة الاختبار',
              'status': 'ACTIVE',
              'is_enabled': false,
              'effective_enabled': false,
              'use_custom_gateway': true,
            },
          ],
        });

        expect(result.platformSmsEnabled, isTrue);
        expect(result.providerEnabled, isFalse);
        expect(result.networks, hasLength(1));
        expect(result.networks.single.networkId, 12);
        expect(result.networks.single.name, 'شبكة الاختبار');
        expect(result.networks.single.isEnabled, isFalse);
        expect(result.networks.single.hasEnabledTypes, isFalse);
        expect(result.networks.single.useCustomGateway, isTrue);
      },
    );

    test('handles an empty owned network collection', () {
      final result = SmsSettingsOverviewEntity.fromJson({
        'platform': {'sms_enabled': false},
        'provider': {'enabled': false},
        'networks': <Map<String, dynamic>>[],
      });

      expect(result.platformSmsEnabled, isFalse);
      expect(result.networks, isEmpty);
    });
  });
}
