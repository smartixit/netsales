import '../core/document_type_id.dart';
import '../core/template_id.dart';
import '../core/template_version.dart';
import '../rendering/document_page_profile.dart';
import '../document/document_theme_definition.dart';
import 'template_capabilities.dart';

/// PDF/Flutter composition strategy selected by one exact template version.
enum DocumentTemplateLayout { standard, executive, compact, receipt }

/// Immutable metadata and visual contract describing one exact template.
final class DocumentTemplateDefinition {
  DocumentTemplateDefinition({
    required this.id,
    required this.version,
    required this.documentTypeId,
    required String displayName,
    required Iterable<String> supportedLocaleTags,
    required this.capabilities,
    required this.theme,
    required this.pageProfile,
    required this.layout,
    this.description,
    this.isDefault = false,
  }) : displayName = _requireText(displayName, 'displayName'),
       supportedLocaleTags = _normalizeLocaleTags(supportedLocaleTags) {
    if (this.supportedLocaleTags.isEmpty) {
      throw ArgumentError(
        'A document template must declare at least one supported locale.',
      );
    }
  }

  final TemplateId id;
  final TemplateVersion version;
  final DocumentTypeId documentTypeId;
  final String displayName;
  final String? description;
  final Set<String> supportedLocaleTags;
  final TemplateCapabilities capabilities;
  final DocumentThemeDefinition theme;
  final DocumentPageProfile pageProfile;
  final bool isDefault;

  /// Controls intentional composition, not merely template metadata.
  final DocumentTemplateLayout layout;

  String get versionedKey => '${id.value}@$version';

  bool supportsLocale(String languageTag) {
    final normalized = languageTag.toLowerCase();
    return supportedLocaleTags.any((supported) {
      final candidate = supported.toLowerCase();
      return normalized == candidate || normalized.startsWith('$candidate-');
    });
  }

  static String _requireText(String value, String name) {
    if (value.trim().isEmpty) {
      throw ArgumentError.value(value, name, 'Must not be empty.');
    }
    return value;
  }

  static Set<String> _normalizeLocaleTags(Iterable<String> values) {
    final normalized = <String>{};
    for (final value in values) {
      final tag = value.trim();
      if (tag != value ||
          !RegExp(r'^[A-Za-z]{2,8}(?:-[A-Za-z0-9]{1,8})*$').hasMatch(tag)) {
        throw ArgumentError.value(
          value,
          'supportedLocaleTags',
          'Contains an invalid or untrimmed language tag.',
        );
      }
      normalized.add(tag);
    }
    return Set<String>.unmodifiable(normalized);
  }
}
