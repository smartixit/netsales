import 'package:pdf/pdf.dart';

import '../../document/document_theme_definition.dart';

/// PDF color adapter for the shared renderer-neutral document theme.
final class PdfThemeTokens {
  PdfThemeTokens._(this.theme)
    : primary = parseHex(theme.colors.primary),
      secondary = parseHex(theme.colors.secondary),
      accent = parseHex(theme.colors.accent),
      deepPrimary = darken(parseHex(theme.colors.primary), 0.38),
      canvas = parseHex(theme.colors.canvas),
      surface = parseHex(theme.colors.surface),
      surfaceAlt = parseHex(theme.colors.surfaceSubtle),
      textPrimary = parseHex(theme.colors.textPrimary),
      textSecondary = parseHex(theme.colors.textSecondary),
      textMuted = parseHex(theme.colors.textMuted),
      border = parseHex(theme.colors.border),
      borderLight = parseHex(theme.colors.borderSubtle),
      success = parseHex(theme.colors.success),
      warning = parseHex(theme.colors.warning),
      danger = parseHex(theme.colors.danger),
      info = parseHex(theme.colors.info),
      white = parseHex(theme.colors.white);

  factory PdfThemeTokens.fromTheme(DocumentThemeDefinition theme) =>
      PdfThemeTokens._(theme);

  final DocumentThemeDefinition theme;
  final PdfColor primary;
  final PdfColor secondary;
  final PdfColor accent;
  final PdfColor deepPrimary;
  final PdfColor canvas;
  final PdfColor surface;
  final PdfColor surfaceAlt;
  final PdfColor textPrimary;
  final PdfColor textSecondary;
  final PdfColor textMuted;
  final PdfColor border;
  final PdfColor borderLight;
  final PdfColor success;
  final PdfColor warning;
  final PdfColor danger;
  final PdfColor info;
  final PdfColor white;

  /// Generates an opaque tint to avoid alpha-compositing differences in PDF viewers.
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
    if (!RegExp(r'^[0-9A-Fa-f]{6}$').hasMatch(normalized)) {
      throw ArgumentError.value(hex, 'hex', 'Expected a six-digit RGB value.');
    }
    final value = int.parse('FF$normalized', radix: 16);
    return PdfColor.fromInt(value);
  }
}
