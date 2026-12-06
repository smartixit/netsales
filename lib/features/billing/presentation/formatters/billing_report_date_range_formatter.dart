import 'package:document_engine/document_engine.dart';

class BillingReportDateRangeFormatter {
  const BillingReportDateRangeFormatter._();

  static String label({
    required String title,
    required ReportFilterValue? value,
  }) {
    if (value is! ReportDateFilterValue) return title;
    final date = value.value;
    return '$title \${date.year.toString().padLeft(4, '0')}-'
        '\${date.month.toString().padLeft(2, '0')}-'
        '\${date.day.toString().padLeft(2, '0')}';
  }
}
