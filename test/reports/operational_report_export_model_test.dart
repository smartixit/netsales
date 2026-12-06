import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/reports/data/models/operational_report_export_model.dart';

void main() {
  group('OperationalReportExportModel', () {
    test('maps export metadata and expiry from the API response', () {
      final model = OperationalReportExportModel.fromJson({
        'export_id': 'export-42',
        'status': 'READY',
        'status_label': 'جاهز للتنزيل',
        'record_count': 125,
        'artifact_size': 4096,
        'download_url': 'https://example.com/report.csv',
        'failure_code': null,
        'report_type': 'sales',
        'report_type_label': 'تقرير المبيعات',
        'expires_at': '2026-12-07T10:30:00Z',
      });

      expect(model.exportId, 'export-42');
      expect(model.status, 'READY');
      expect(model.reportType, 'sales');
      expect(model.reportTypeLabel, 'تقرير المبيعات');
      expect(model.expiresAt, DateTime.parse('2026-12-07T10:30:00Z'));
      expect(model.recordCount, 125);
      expect(model.artifactSize, 4096);
      expect(model.downloadUrl, 'https://example.com/report.csv');
    });

    test('accepts export_uuid and missing optional metadata', () {
      final model = OperationalReportExportModel.fromJson({
        'export_uuid': 'export-uuid-1',
        'status': 'QUEUED',
      });

      expect(model.exportId, 'export-uuid-1');
      expect(model.reportType, isNull);
      expect(model.reportTypeLabel, isNull);
      expect(model.expiresAt, isNull);
    });

    test('rejects a response that is not a JSON object', () {
      expect(
        () => OperationalReportExportModel.fromJson('invalid'),
        throwsFormatException,
      );
    });
  });
}
