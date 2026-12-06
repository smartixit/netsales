import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/presentation/reports/operational_report_chart_label_mapper.dart';

void main() {
  group('OperationalReportChartLabelMapper', () {
    test(
      'uses report wire identifiers to localize wallet chart categories',
      () {
        expect(
          OperationalReportChartLabelMapper.resolve(
            reportType: 'network_wallet_statement',
            rawValue: 'DEPOSIT',
          ),
          isNot('DEPOSIT'),
        );
        expect(
          OperationalReportChartLabelMapper.resolve(
            reportType: 'pos_wallet_statement',
            rawValue: 'WITHDRAW',
          ),
          isNot('WITHDRAW'),
        );
      },
    );

    test('localizes payment and request chart categories', () {
      expect(
        OperationalReportChartLabelMapper.resolve(
          reportType: 'sales',
          rawValue: 'PAID',
        ),
        isNot('PAID'),
      );
      expect(
        OperationalReportChartLabelMapper.resolve(
          reportType: 'requests',
          rawValue: 'PENDING',
        ),
        isNot('PENDING'),
      );
    });

    test(
      'leaves unknown categories visible instead of dropping their value',
      () {
        expect(
          OperationalReportChartLabelMapper.resolve(
            reportType: 'new_report_type',
            rawValue: 'CUSTOM_CATEGORY',
          ),
          'CUSTOM_CATEGORY',
        );
      },
    );
  });
}
