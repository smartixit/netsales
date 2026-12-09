import 'dart:typed_data';

import 'package:document_engine/document_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_document_artifact.dart';
import 'package:netsales/features/reports/presentation/mappers/operational_report_document_artifact_mapper.dart';

void main() {
  test(
    'maps immutable report artifact metadata and bytes to the engine type',
    () {
      final sourceBytes = Uint8List.fromList([37, 80, 68, 70]);
      final source = OperationalReportDocumentArtifact(
        documentId: DocumentId('reports.summary.1'),
        templateId: TemplateId('reports.summary.standard'),
        templateVersion: TemplateVersion(major: 1, minor: 2, patch: 0),
        schemaVersion: 3,
        rendererId: 'netsales.pdf',
        rendererVersion: '2.1.0',
        generatedAt: DateTime.utc(2026, 12, 9, 12),
        bytes: sourceBytes,
        pageCount: 2,
      );

      sourceBytes[0] = 0;

      final mapped =
          OperationalReportDocumentArtifactMapper.toDocumentEngineArtifact(
            source,
          );

      expect(mapped.documentId, source.documentId);
      expect(mapped.templateId, source.templateId);
      expect(mapped.templateVersion, source.templateVersion);
      expect(mapped.schemaVersion, source.schemaVersion);
      expect(mapped.rendererId, source.rendererId);
      expect(mapped.rendererVersion, source.rendererVersion);
      expect(mapped.generatedAt, source.generatedAt);
      expect(mapped.bytes, [37, 80, 68, 70]);
      expect(mapped.pageCount, 2);
      expect(mapped.sha256, isNotEmpty);
    },
  );

  test('exposes defensive copies for the report artifact bytes', () {
    final artifact = OperationalReportDocumentArtifact(
      documentId: DocumentId('reports.summary.2'),
      templateId: TemplateId('reports.summary.standard'),
      templateVersion: TemplateVersion(major: 1, minor: 0, patch: 0),
      schemaVersion: 1,
      rendererId: 'netsales.pdf',
      rendererVersion: '1.0.0',
      generatedAt: DateTime.utc(2026, 12, 9),
      bytes: Uint8List.fromList([1, 2, 3]),
    );

    final bytes = artifact.bytes;
    bytes[0] = 9;

    expect(artifact.bytes, [1, 2, 3]);
    expect(artifact.byteLength, 3);
  });
}
