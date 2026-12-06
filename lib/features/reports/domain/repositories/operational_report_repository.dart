import 'package:netsales/features/reports/domain/entities/operational_report_filter_display.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_operation_result.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_file_save_result.dart';

import 'dart:typed_data';

import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_export.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_catalog.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_record.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_summary.dart';
import 'package:document_engine/document_engine.dart';

abstract interface class OperationalReportRepository {
  Future<OperationalReportCatalog> getCatalog({
    required int networkId,
    int? posId,
  });

  Future<PaginatedList<OperationalReportRecord>> getReport({
    required OperationalReportType type,
    required int networkId,
    int? posId,
    required ReportCriteria criteria,
    String? cursor,
    int perPage = 25,
  });

  Future<OperationalReportSummary> getSummary({
    required OperationalReportType type,
    required int networkId,
    int? posId,
    required ReportCriteria criteria,
  });

  Future<Uint8List> generateSummaryPdfPreview({
    required OperationalReportType type,
    required String pageProfileId,
    required OperationalReportSummary summary,
    required String organizationName,
    String? logoUrl,
    required List<OperationalReportFilterDisplay> activeFilters,
    String? scopeLabel,
    required ReportPresentationOptions presentation,
  });

  Future<OperationalReportExport> requestExport({
    required OperationalReportType type,
    required int networkId,
    int? posId,
    required ReportCriteria criteria,
  });

  Future<OperationalReportExport> getExportStatus(String exportId);

  Future<bool> saveSummaryPdf({
    required OperationalReportType type,
    required String pageProfileId,
    required OperationalReportSummary summary,
    required String organizationName,
    String? logoUrl,
    required List<OperationalReportFilterDisplay> activeFilters,
    String? scopeLabel,
    required ReportPresentationOptions presentation,
  });

  Future<bool> shareSummaryPdf({
    required OperationalReportType type,
    required String pageProfileId,
    required OperationalReportSummary summary,
    required String organizationName,
    String? logoUrl,
    required List<OperationalReportFilterDisplay> activeFilters,
    String? scopeLabel,
    required ReportPresentationOptions presentation,
  });

  Future<bool> printSummaryPdf({
    required OperationalReportType type,
    required String pageProfileId,
    required OperationalReportSummary summary,
    required String organizationName,
    String? logoUrl,
    required List<OperationalReportFilterDisplay> activeFilters,
    String? scopeLabel,
    required ReportPresentationOptions presentation,
  });

  Future<bool> saveDetailedPdf({
    required OperationalReportType type,
    required OperationalReportCatalogEntry entry,
    required List<OperationalReportRecord> records,
    required ReportPresentationOptions presentation,
    required OperationalReportSummary summary,
    required String pageProfileId,
    required String organizationName,
    String? logoUrl,
    required List<OperationalReportFilterDisplay> activeFilters,
    String? scopeLabel,
  });

  Future<List<SavedReportPreset>> getPresets({
    required OperationalReportType type,
    required int networkId,
    int? posId,
  });
  Future<OperationalReportOperationResult<SavedReportPreset>> savePreset({
    required OperationalReportType type,
    required int networkId,
    int? posId,
    required String name,
    required int reportSchemaVersion,
    required ReportCriteria criteria,
    required ReportPresentationOptions presentation,
  });
  Future<OperationalReportOperationResult<SavedReportPreset>> updatePreset({
    required String presetId,
    required OperationalReportType type,
    required int networkId,
    int? posId,
    required String name,
    required int reportSchemaVersion,
    required ReportCriteria criteria,
    required ReportPresentationOptions presentation,
  });
  Future<OperationalReportOperationResult<bool>> deletePreset({
    required String presetId,
    required OperationalReportType type,
    required int networkId,
    int? posId,
  });

  Future<Uint8List?> downloadExport(String url);

  Future<OperationalReportFileSaveResult> saveExportFile({
    required Uint8List bytes,
    required String fileName,
  });
}
