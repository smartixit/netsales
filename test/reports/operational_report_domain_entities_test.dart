import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_export.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_operation_result.dart';

void main() {
  group('OperationalReportExport', () {
    test('recognizes each asynchronous export status', () {
      const queued = OperationalReportExport(
        exportId: 'export-1',
        status: 'QUEUED',
      );
      const processing = OperationalReportExport(
        exportId: 'export-2',
        status: 'PROCESSING',
      );
      const ready = OperationalReportExport(
        exportId: 'export-3',
        status: 'READY',
      );
      const failed = OperationalReportExport(
        exportId: 'export-4',
        status: 'FAILED',
      );
      const expired = OperationalReportExport(
        exportId: 'export-5',
        status: 'EXPIRED',
      );

      expect(queued.isPending, isTrue);
      expect(processing.isPending, isTrue);
      expect(ready.isReady, isTrue);
      expect(failed.isFailed, isTrue);
      expect(expired.isExpired, isTrue);
      expect(expired.isPending, isFalse);
    });

    test('copyWith retains identity and existing metadata', () {
      final initial = OperationalReportExport(
        exportId: 'export-42',
        status: 'READY',
        statusLabel: 'جاهز للتنزيل',
        recordCount: 25,
        artifactSize: 2048,
        reportType: 'sales',
        reportTypeLabel: 'المبيعات',
        operationMessage: 'تم استلام طلب التقرير.',
      );

      final downloaded = initial.copyWith(isDownloaded: true);

      expect(downloaded.exportId, 'export-42');
      expect(downloaded.status, 'READY');
      expect(downloaded.reportType, 'sales');
      expect(downloaded.reportTypeLabel, 'المبيعات');
      expect(downloaded.recordCount, 25);
      expect(downloaded.artifactSize, 2048);
      expect(downloaded.operationMessage, 'تم استلام طلب التقرير.');
      expect(downloaded.isDownloaded, isTrue);
      expect(initial.isDownloaded, isFalse);
    });
  });

  group('OperationalReportOperationResult', () {
    test('keeps the original backend message with the returned data', () {
      const result = OperationalReportOperationResult<int>(
        data: 7,
        message: 'تم حفظ الإعداد بنجاح من الخادم.',
      );

      expect(result.data, 7);
      expect(result.message, 'تم حفظ الإعداد بنجاح من الخادم.');
    });
  });
}
