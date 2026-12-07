import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_record.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';
import 'package:netsales/features/reports/presentation/mappers/operational_report_record_card_mapper.dart';

void main() {
  group('OperationalReportRecordCardMapper', () {
    test('uses the record currency when it is valid', () {
      final model = OperationalReportRecordCardMapper.map(
        record: const OperationalReportRecord({
          'invoice_uuid': 'INV-001',
          'invoice_date': '2026-12-01',
          'invoice_total_amount': '125.50',
          'payment_status': 'PAID',
          'currency_code': 'USD',
        }),
        type: OperationalReportType.sales,
        currencyCode: 'YER',
      );

      expect(model.reference, 'INV-001');
      expect(model.amount, contains('USD'));
      expect(model.amount, isNot(contains('YER')));
    });

    test('does not invent a currency when both sources are invalid', () {
      final model = OperationalReportRecordCardMapper.map(
        record: const OperationalReportRecord({
          'invoice_uuid': 'INV-002',
          'invoice_total_amount': '125.50',
          'paid_amount': '25.50',
          'remaining_amount': '100.00',
          'payment_status': 'UNPAID',
          'currency_code': 'INVALID',
        }),
        type: OperationalReportType.sales,
        currencyCode: '',
      );

      expect(model.amount, 'غير متاح');
      expect(model.detail, contains('غير متاح'));
    });

    test(
      'localizes the payment status through the enum presentation registry',
      () {
        final model = OperationalReportRecordCardMapper.map(
          record: const OperationalReportRecord({
            'invoice_uuid': 'INV-003',
            'invoice_total_amount': '1.00',
            'currency_code': 'YER',
            'payment_status': 'PAID',
          }),
          type: OperationalReportType.sales,
          currencyCode: 'YER',
        );

        expect(model.statusPresentation.isKnown, isTrue);
        expect(model.statusPresentation.label, isNot('PAID'));
      },
    );
  });
}
