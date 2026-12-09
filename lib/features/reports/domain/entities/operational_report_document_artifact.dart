import 'dart:typed_data';

import 'package:document_engine/document_engine_domain.dart';

/// Immutable PDF bytes and stable provenance, independent from the renderer's
/// concrete artifact implementation.
final class OperationalReportDocumentArtifact {
  OperationalReportDocumentArtifact({
    required this.documentId,
    required this.templateId,
    required this.templateVersion,
    required this.schemaVersion,
    required this.rendererId,
    required this.rendererVersion,
    required this.generatedAt,
    required Uint8List bytes,
    this.pageCount,
  }) : _bytes = Uint8List.fromList(bytes) {
    if (schemaVersion < 1) {
      throw ArgumentError.value(
        schemaVersion,
        'schemaVersion',
        'Must be positive.',
      );
    }
    if (rendererId.trim().isEmpty || rendererVersion.trim().isEmpty) {
      throw ArgumentError('Renderer identity and version must be supplied.');
    }
    if (_bytes.isEmpty) {
      throw ArgumentError.value(bytes.length, 'bytes', 'Must not be empty.');
    }
    if (pageCount != null && pageCount! < 1) {
      throw ArgumentError.value(pageCount, 'pageCount', 'Must be positive.');
    }
  }

  final DocumentId documentId;
  final TemplateId templateId;
  final TemplateVersion templateVersion;
  final int schemaVersion;
  final String rendererId;
  final String rendererVersion;
  final DateTime generatedAt;
  final Uint8List _bytes;
  final int? pageCount;

  Uint8List get bytes => Uint8List.fromList(_bytes);

  int get byteLength => _bytes.length;
}
