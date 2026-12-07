import 'package:netsales/core/utils/amount_formatter.dart';

class BillingReportSummaryValueFormatter {
  const BillingReportSummaryValueFormatter._();

  static String format(String key, Object? value) {
    if (value == null) return '—';

    final isAmount =
        key.endsWith('_minor') ||
        key == 'amount' ||
        key == 'mrr' ||
        key == 'arr' ||
        key.contains('revenue');

    if (isAmount &&
        (value is num || num.tryParse(value.toString()) != null)) {
      return AmountFormatter.format(value.toString());
    }

    return value.toString();
  }
}
