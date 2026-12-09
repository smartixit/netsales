import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/expenses/data/models/expense_model.dart';

void main() {
  group('ExpenseModel network resource contract', () {
    test('reads the network logo from the canonical database column key', () {
      final model = ExpenseModel.fromJson({
        'expense_id': 1,
        'expense_uuid': 'EXP-0001',
        'network_id': 2,
        'expense_total_amount': 100,
        'network': {
          'network_name': 'شبكة الاختبار',
          'network_profile_logo': 'https://example.com/network.png',
          'network_phone_number': '771234567',
        },
      });

      expect(model.networkName, 'شبكة الاختبار');
      expect(model.networkLogo, 'https://example.com/network.png');
      expect(model.networkPhoneNumber, '771234567');
    });

    test('does not accept alternate logo keys for the network resource', () {
      final model = ExpenseModel.fromJson({
        'expense_id': 1,
        'expense_uuid': 'EXP-0001',
        'network_id': 2,
        'expense_total_amount': 100,
        'network': {
          'logo_url': 'https://example.com/legacy.png',
          'logo': 'https://example.com/other-legacy.png',
        },
      });

      expect(model.networkLogo, isNull);
    });
  });
}
