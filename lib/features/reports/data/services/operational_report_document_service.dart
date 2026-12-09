import 'package:document_engine/document_engine.dart';
import 'package:netsales/core/services/document_engine_pdf_service.dart';
import 'package:netsales/features/reports/data/factories/operational_report_document_snapshot_factory.dart';
import 'package:netsales/features/reports/data/services/operational_report_document_template_registry.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_document_artifact.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_document_preview.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_filter_display.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_summary.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';

/// Builds a branded executive PDF from server-calculated report aggregates.
/// Detailed row exports remain available through the server CSV export job.
class OperationalReportDocumentService {
  OperationalReportDocumentService._();

  static final OperationalReportDocumentService instance =
      OperationalReportDocumentService._();

  Future<OperationalReportDocumentPreview> generateSummaryPreview({
    required ReportDefinition definition,
    required OperationalReportType type,
    required String pageProfileId,
    required OperationalReportSummary summary,
    required String organizationName,
    String? logoUrl,
    required List<OperationalReportFilterDisplay> activeFilters,
    String? scopeLabel,
    required ReportPresentationOptions presentation,
  }) async {
    final normalizedOrganization = organizationName.trim().isEmpty
        ? 'NetSales'
        : organizationName.trim();
    final branding = await DocumentEnginePdfService.instance.loadBranding(
      organizationName: normalizedOrganization,
      tagline: 'التقارير التشغيلية — NetSales',
      logoUrl: logoUrl,
    );
    final logoBytes = branding.logoBytes;

    final template = OperationalReportDocumentTemplateRegistry.resolve(
      type: type,
      definition: definition,
      presentation: presentation,
      pageProfileId: pageProfileId,
    );

    final generatedAt = DateTime.now();
    final snapshot = OperationalReportDocumentSnapshotFactory.build(
      type: type,
      summary: summary,
      organizationName: normalizedOrganization,
      activeFilters: activeFilters,
      scopeLabel: scopeLabel,
      generatedAt: generatedAt,
      presentation: presentation,
    );

    final artifact = await DocumentEnginePdfService.instance.render(
      snapshot: snapshot,
      template: template,
      options: DocumentRenderOptions(
        showPageNumbers: true,
        documentClassification: 'تقرير تشغيلي داخلي',
        generatedAt: generatedAt,
        coverPage: true,
        coverTitle: 'التقرير التنفيذي',
        coverSubtitle: OperationalReportDocumentSnapshotFactory.reportTitle(
          summary,
          type,
        ),
        reportCategory:
            OperationalReportDocumentSnapshotFactory.hasText(scopeLabel)
            ? scopeLabel!.trim()
            : 'تقرير تنفيذي',
        reportReferenceCode: 'RPT-${type.wireValue.toUpperCase()}',
        coverMetadata: {
          'الجهة': normalizedOrganization,
          if (OperationalReportDocumentSnapshotFactory.hasText(scopeLabel))
            'النطاق': scopeLabel!.trim(),
          'تاريخ الإصدار': OperationalReportDocumentSnapshotFactory.formatDate(
            generatedAt,
          ),
        },
        headerText:
            '$normalizedOrganization · ${OperationalReportDocumentSnapshotFactory.reportTitle(summary, type)}',
        footerText:
            'ملخص تنفيذي محسوب على كامل النتائج المطابقة للفلاتر المحددة',
        watermark: logoBytes == null
            ? null
            : DocumentWatermark(
                imageBytes: logoBytes,
                opacity: 0.06,
                angleRadians: 0,
                widthFactor: 0.54,
                heightFactor: 0.42,
              ),
        branding: branding,
        maxPages: 20,
      ),
    );
    return OperationalReportDocumentPreview(
      snapshot: snapshot,
      template: template,
      branding: branding,
      artifact: OperationalReportDocumentArtifact(
        documentId: artifact.documentId,
        templateId: artifact.templateId,
        templateVersion: artifact.templateVersion,
        schemaVersion: artifact.schemaVersion,
        rendererId: artifact.rendererId,
        rendererVersion: artifact.rendererVersion,
        generatedAt: artifact.generatedAt,
        bytes: artifact.bytes,
        pageCount: artifact.pageCount,
      ),
    );
  }
}
