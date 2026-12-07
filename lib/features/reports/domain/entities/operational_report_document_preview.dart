import 'package:document_engine/document_engine.dart';

/// One generated report preview, pairing the exact semantic input with the
/// immutable PDF artifact rendered from that same input.
final class OperationalReportDocumentPreview {
  const OperationalReportDocumentPreview({
    required this.snapshot,
    required this.template,
    required this.branding,
    required this.artifact,
  });

  final DocumentSnapshot snapshot;
  final DocumentTemplateDefinition template;
  final DocumentBranding branding;
  final DocumentArtifact artifact;
}
