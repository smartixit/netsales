import 'package:document_engine/document_engine.dart';
import 'package:netsales/core/themes/netsales_document_theme.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';

/// Resolves server-declared operational report template references to local,
/// immutable composition and theme definitions.
///
/// The server catalog owns the selectable template ID/version, locales, and
/// page-profile identifiers. This registry owns only the local visual contract.
/// No selection is inferred when the presentation contract is incomplete.
final class OperationalReportDocumentTemplateRegistry {
  OperationalReportDocumentTemplateRegistry._();

  static DocumentTemplateDefinition resolve({
    required OperationalReportType type,
    required ReportDefinition definition,
    required ReportPresentationOptions presentation,
    required String pageProfileId,
  }) {
    final selected = presentation.template;
    if (selected == null) {
      throw StateError('يجب اختيار قالب التقرير وإصداره قبل إنشاء المستند.');
    }

    final catalogTemplate = definition.templates
        .where(
          (item) =>
              item.id == selected.id && item.version == selected.version,
        )
        .firstOrNull;
    if (catalogTemplate == null) {
      throw StateError(
        'القالب أو إصداره غير موجود في تعريف التقرير الحالي.',
      );
    }

    final languageTag = presentation.languageTag;
    if (languageTag == null || languageTag.trim().isEmpty) {
      throw StateError('يجب اختيار لغة المستند قبل إنشائه.');
    }
    if (!definition.supportedLocaleTags.any(
      (tag) => tag.toLowerCase() == languageTag.toLowerCase(),
    )) {
      throw UnsupportedError('لغة المستند غير مدعومة: $languageTag');
    }

    if (!definition.pageProfileIds.contains(pageProfileId)) {
      throw UnsupportedError(
        'حجم الصفحة غير مدرج ضمن تعريف التقرير: $pageProfileId',
      );
    }

    final pageProfile = _pageProfile(pageProfileId);

    final expectedId =
        'netsales.operational-report.${type.wireValue}.executive';
    if (selected.id.value != expectedId) {
      throw StateError(
        'معرف القالب لا يطابق نوع التقرير: ${selected.id.value}',
      );
    }
    if (selected.version != TemplateVersion(major: 1, minor: 0, patch: 0)) {
      throw UnsupportedError(
        'إصدار القالب لا يملك تعريفاً بصرياً مسجلاً: ${selected.version}',
      );
    }

    final pageCapability =
        pageProfile.orientation == DocumentPageOrientation.portrait
            ? TemplateCapability.portraitPage
            : TemplateCapability.landscapePage;
    final registry = TemplateRegistry();
    final template = DocumentTemplateDefinition(
      id: selected.id,
      version: selected.version,
      documentTypeId: DocumentTypeId('netsales.operational-report'),
      displayName: 'NetSales ${type.wireValue} Executive Report',
      description: 'Versioned operational report document design.',
      supportedLocaleTags: definition.supportedLocaleTags,
      capabilities: TemplateCapabilities({
        TemplateCapability.coverPage,
        TemplateCapability.repeatingHeader,
        TemplateCapability.repeatingFooter,
        TemplateCapability.pageNumbering,
        TemplateCapability.tables,
        TemplateCapability.metrics,
        TemplateCapability.charts,
        TemplateCapability.watermark,
        pageCapability,
      }),
      theme: NetSalesDocumentThemes.executiveEditorial,
      pageProfile: pageProfile,
      layout: DocumentTemplateLayout.executive,
    );
    registry.register(template);

    return registry.require(id: selected.id, version: selected.version);
  }
  static DocumentPageProfile _pageProfile(String id) => switch (id) {
    'a4-portrait' => DocumentPageProfile.a4Portrait(
      marginTop: 38,
      marginRight: 36,
      marginBottom: 42,
      marginLeft: 36,
    ),
    'a4-landscape' => DocumentPageProfile.a4Landscape(
      marginTop: 38,
      marginRight: 36,
      marginBottom: 42,
      marginLeft: 36,
    ),
    'a5-portrait' => DocumentPageProfile.a5Portrait(
      marginTop: 28,
      marginRight: 28,
      marginBottom: 32,
      marginLeft: 28,
    ),
    'a5-landscape' => DocumentPageProfile.a5Landscape(
      marginTop: 28,
      marginRight: 28,
      marginBottom: 32,
      marginLeft: 28,
    ),
    'letter-portrait' => DocumentPageProfile.letterPortrait(
      marginTop: 38,
      marginRight: 36,
      marginBottom: 42,
      marginLeft: 36,
    ),
    _ => throw UnsupportedError(
      'ملف الصفحة ليس له تعريف بصري مسجل: $id',
    ),
  };

}
