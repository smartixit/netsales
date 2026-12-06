import 'dart:typed_data';

import 'package:netsales/features/billing/domain/entities/billing_report_export_result.dart';

abstract interface class BillingReportDocumentExporter {
  Future<BillingReportExportResult> saveCsv({
    required Uint8List bytes,
    required String reportType,
  });

  Future<BillingReportExportResult> exportSummary({
    required String reportType,
    required String reportLabel,
    required Map<String, dynamic> summary,
    required bool includeMetrics,
    required bool includeCharts,
    required List<Map<String, dynamic>> charts,
    required List<Map<String, dynamic>> rows,
    required List<Map<String, dynamic>> columns,
    required String localeTag,
    required String? fromDate,
    required String? toDate,
    required String? status,
    required String? search,
    required bool Function() isCurrent,
  });
}
