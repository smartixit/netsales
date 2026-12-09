import 'package:document_engine/document_engine.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_document_artifact.dart';

/// Converts the report-domain artifact contract into the rendering engine's
/// preview type at the presentation boundary.
abstract final class OperationalReportDocumentArtifactMapper {
  static DocumentArtifact toDocumentEngineArtifact(
    OperationalReportDocumentArtifact artifact,
  ) => DocumentArtifact(
    documentId: artifact.documentId,
    templateId: artifact.templateId,
    templateVersion: artifact.templateVersion,
    schemaVersion: artifact.schemaVersion,
    rendererId: artifact.rendererId,
    rendererVersion: artifact.rendererVersion,
    generatedAt: artifact.generatedAt,
    bytes: artifact.bytes,
    pageCount: artifact.pageCount,
  );
}
