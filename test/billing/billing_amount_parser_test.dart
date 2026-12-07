import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/billing/domain/entities/billing_amount_parser.dart';

void main() {
  group('BillingAmountParser', () {
    test('converts decimal input exactly for two decimal places', () {
      expect(BillingAmountParser.toMinor('125.40', 2), 12540);
    });

    test('normalizes Arabic digits and decimal separator', () {
      expect(BillingAmountParser.toMinor('١٢٣٫٤٥', 2), 12345);
      expect(BillingAmountParser.toMinor('۱۲۳٫۴۵', 2), 12345);
    });

    test('converts currencies without fractional minor units', () {
      expect(BillingAmountParser.toMinor('125', 0), 125);
    });

    test('pads fractional digits to the currency precision', () {
      expect(BillingAmountParser.toMinor('12.5', 3), 12500);
    });

    test('accepts valid thousands grouping without losing exact minor units', () {
      expect(BillingAmountParser.toMinor('1,200.00', 2), 120000);
      expect(BillingAmountParser.toMinor('12,500.75', 2), 1250075);
      expect(BillingAmountParser.toMinor('1,234,567.89', 2), 123456789);
      expect(BillingAmountParser.toMinor('١٬٢٣٤٫٥٠', 2), 123450);
    });

    test('rejects malformed grouping, excess precision and negative amounts', () {
      expect(BillingAmountParser.toMinor('12.345', 2), isNull);
      expect(BillingAmountParser.toMinor('12,34.00', 2), isNull);
      expect(BillingAmountParser.toMinor('1,20,000.00', 2), isNull);
      expect(BillingAmountParser.toMinor('-1.00', 2), isNull);
    });

    test('rejects zero, invalid precision and integer overflow', () {
      expect(BillingAmountParser.toMinor('0.00', 2), isNull);
      expect(BillingAmountParser.toMinor('1', 10), isNull);
      expect(
        BillingAmountParser.toMinor('999999999999999999999999', 2),
        isNull,
      );
    });
  });
}
