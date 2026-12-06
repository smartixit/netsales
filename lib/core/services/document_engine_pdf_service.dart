import 'dart:typed_data';

import 'package:document_engine/document_engine.dart';
import 'package:netsales/core/services/document_engine_brand_asset_service.dart';
import 'package:netsales/core/services/document_engine_font_service.dart';

/// Shared application boundary for official PDFs.
///
/// Owns the approved IBM Plex Sans Arabic assets and Payv shaping provider;
/// feature services supply document meaning and never select a fallback font.
class DocumentEnginePdfService {
  DocumentEnginePdfService._();

  static final DocumentEnginePdfService instance = DocumentEnginePdfService._();

  Future<DocumentBranding> loadBranding({
    required String organizationName,
    required String tagline,
    String? logoUrl,
  }) async {
    final logo = await DocumentEngineBrandAssetService.instance
        .resolveLogoBytes(logoUrl);
    final appLogo = await DocumentEngineBrandAssetService.instance
        .resolveLogoBytes(null);
    final fonts = DocumentEngineFontService.instance;

    return DocumentBranding(
      organizationName: organizationName,
      tagline: tagline,
      systemName: 'NetSales',
      systemBadgeText: 'NETSALES  |  نت سيلز',
      footerAttribution: 'تم إنشاء هذا المستند بواسطة نظام NetSales للمبيعات والشبكات',
      logoBytes: logo,
      appLogoBytes: appLogo,
      fonts: await fonts.loadArabicBrandingFonts(),
    );
  }

  Future<DocumentArtifact> render({
    required DocumentSnapshot snapshot,
    required DocumentTemplateDefinition template,
    required DocumentRenderOptions options,
  }) async {
    final result = await PdfDocumentRenderer(
      textShapingProvider: await DocumentEngineFontService.instance
          .arabicTextShapingProvider(),
    ).render(
      snapshot: snapshot,
      template: template,
      options: options,
    );

    if (result is DocumentRenderSuccess) return result.artifact;
    if (result is DocumentRenderFailure) throw StateError(result.message);
    throw StateError('تعذر إنشاء مستند PDF.');
  }

}
