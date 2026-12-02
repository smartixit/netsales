import 'package:pdf/pdf.dart';

import '../../document/document_branding.dart';

/// Resolved enterprise PDF color tokens derived from [DocumentBranding].
///
/// Keeps 90% of the page on crisp neutral surfaces while reserving brand
/// colors for intentional structural accents.
final class PdfThemeTokens {
  PdfThemeTokens({
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.deepPrimary,
    required this.surface,
    required this.textPrimary,
    required this.textMuted,
  });

  factory PdfThemeTokens.fromBranding(DocumentBranding? branding) {
    final primary = parseHex(branding?.primaryColor ?? '059669');
    final secondary = parseHex(branding?.secondaryColor ?? '0D9488');
    final accent = parseHex(branding?.accentColor ?? '10B981');
    return PdfThemeTokens(
      primary: primary,
      secondary: secondary,
      accent: accent,
      deepPrimary: darken(primary, 0.38),
      surface: parseHex(branding?.surfaceColor ?? 'F8FAFC'),
      textPrimary: parseHex(branding?.textColor ?? '0F172A'),
      textMuted: parseHex(branding?.mutedTextColor ?? '64748B'),
    );
  }

  final PdfColor primary;
  final PdfColor secondary;
  final PdfColor accent;
  final PdfColor deepPrimary;
  final PdfColor surface;
  final PdfColor textPrimary;
  final PdfColor textMuted;

  PdfColor get white => PdfColors.white;
  PdfColor get surfaceAlt => const PdfColor.fromInt(0xFFF8FAFC);
  PdfColor get border => const PdfColor.fromInt(0xFFE2E8F0);
  PdfColor get borderLight => const PdfColor.fromInt(0xFFF1F5F9);
  PdfColor get textSecondary => const PdfColor.fromInt(0xFF334155);

  /// Generates a solid opaque light tint mixed with white to avoid alpha
  /// compositing artifacts in PDF viewers.
  static PdfColor solidTint(PdfColor color, double factor) {
    final r = color.red * factor + (1.0 - factor);
    final g = color.green * factor + (1.0 - factor);
    final b = color.blue * factor + (1.0 - factor);
    return PdfColor(r, g, b);
  }

  static PdfColor darken(PdfColor color, double amount) {
    final factor = (1.0 - amount).clamp(0.0, 1.0);
    return PdfColor(
      color.red * factor,
      color.green * factor,
      color.blue * factor,
    );
  }

  static PdfColor parseHex(String hex) {
    final normalized = hex.replaceAll('#', '').trim();
    final value = int.parse('FF$normalized', radix: 16);
    return PdfColor.fromInt(value);
  }
}
