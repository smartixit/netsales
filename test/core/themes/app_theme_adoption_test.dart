import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/netsales_document_theme.dart';
import 'package:netsales/widgets/charts/analytics_hub/analytics_hub_color_resolver.dart';
import 'package:netsales/widgets/charts/analytics_hub/analytics_hub_models.dart';
import 'package:netsales/widgets/pickers/custom_color_picker.dart';

String _documentHex(Color color) =>
    AppColors.toArgbHex(color).substring(4);

void main() {
  group('Application-wide theme adoption', () {
    test('ARGB serialization preserves the complete color value', () {
      expect(
        AppColors.toArgbHex(AppColors.lightColors.primary),
        '0xFF047857',
      );
      expect(
        AppColors.toArgbHex(AppColors.darkColors.primary),
        '0xFF10B981',
      );
    });

    test('package color picker defaults follow the approved brand token', () {
      final primary = AppColors.lightColors.primary;
      final expectedHex = AppColors.toArgbHex(primary);

      expect(CustomColorPicker.defaultPalette.first, expectedHex);
      expect(CustomColorPicker.parseHex(null), primary);
      expect(CustomColorPicker.parseHex('invalid'), primary);
      expect(CustomColorPicker.toHex(primary), expectedHex);
    });

    test('analytics semantic roles resolve against light and dark palettes', () {
      final roles = <AnalyticsHubColorRole, Color>{
        AnalyticsHubColorRole.primary: AppColors.lightColors.primary,
        AnalyticsHubColorRole.secondary: AppColors.lightColors.secondary,
        AnalyticsHubColorRole.tertiary: AppColors.lightColors.tertiary,
        AnalyticsHubColorRole.success: AppColors.lightColors.success,
        AnalyticsHubColorRole.warning: AppColors.lightColors.warning,
        AnalyticsHubColorRole.danger: AppColors.lightColors.error,
        AnalyticsHubColorRole.info: AppColors.lightColors.info,
        AnalyticsHubColorRole.accent: AppColors.lightColors.purpleAccent,
      };

      for (final entry in roles.entries) {
        expect(
          AnalyticsHubColorResolver.resolve(
            colors: AppColors.lightColors,
            role: entry.key,
          ),
          entry.value,
        );
      }

      expect(
        AnalyticsHubColorResolver.resolve(
          colors: AppColors.darkColors,
          role: AnalyticsHubColorRole.success,
        ),
        AppColors.darkColors.success,
      );

      const override = Color(0xFF123456);
      expect(
        AnalyticsHubColorResolver.resolve(
          colors: AppColors.darkColors,
          role: AnalyticsHubColorRole.primary,
          override: override,
        ),
        override,
      );
    });

    test('PDF document theme derives semantic tokens from AppColors', () {
      final colors = AppColors.lightColors;
      final document = NetSalesDocumentThemes.executiveEditorial;

      expect(document.colors.primary, _documentHex(colors.primary));
      expect(
        document.colors.primaryDeep,
        _documentHex(colors.onPrimaryContainer),
      );
      expect(document.colors.secondary, _documentHex(colors.secondary));
      expect(document.colors.accent, _documentHex(colors.executiveGoldAccent));
      expect(document.colors.canvas, _documentHex(colors.background));
      expect(document.colors.surface, _documentHex(colors.surface));
      expect(
        document.colors.surfaceSubtle,
        _documentHex(colors.surfaceContainerLow),
      );
      expect(document.colors.textPrimary, _documentHex(colors.onSurface));
      expect(
        document.colors.textSecondary,
        _documentHex(colors.onSurfaceVariant),
      );
      expect(document.colors.success, _documentHex(colors.success));
      expect(document.colors.warning, _documentHex(colors.warning));
      expect(document.colors.danger, _documentHex(colors.error));
      expect(document.colors.info, _documentHex(colors.info));

      expect(
        document.charts.palette,
        [
          _documentHex(colors.primary),
          _documentHex(colors.secondary),
          _documentHex(colors.executiveGoldAccent),
          _documentHex(colors.info),
          _documentHex(colors.purpleAccent),
          _documentHex(colors.roseAccent),
        ],
      );
      expect(
        document.tables.headerBackground,
        _documentHex(colors.secondaryContainer),
      );
      expect(
        document.tables.headerText,
        _documentHex(colors.onSecondaryContainer),
      );
      expect(
        document.tables.border,
        _documentHex(colors.outlineVariant),
      );
    });
  });
}
