import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_breakpoints.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/themes/forui_themes.dart';

void main() {
  group('AppForuiThemes', () {
    test('light touch theme maps NetSales light semantic tokens', () {
      final theme = AppForuiThemes.lightTouch;

      expect(theme.colors.brightness, Brightness.light);
      expect(theme.colors.background, AppColors.lightColors.background);
      expect(theme.colors.foreground, AppColors.lightColors.onSurface);
      expect(theme.colors.primary, AppColors.lightColors.primary);
      expect(theme.colors.primaryForeground, AppColors.lightColors.onPrimary);
      expect(theme.colors.netSales.success, AppColors.lightColors.success);
      expect(theme.colors.netSales.warning, AppColors.lightColors.warning);
      expect(theme.colors.netSales.info, AppColors.lightColors.info);
      expect(theme.typography.body.fontFamily, AppTypography.fontFamily);
      expect(theme.typography.display.fontFamily, AppTypography.fontFamily);
    });

    test('dark desktop theme maps NetSales dark semantic tokens', () {
      final theme = AppForuiThemes.darkDesktop;

      expect(theme.colors.brightness, Brightness.dark);
      expect(theme.colors.background, AppColors.darkColors.background);
      expect(theme.colors.foreground, AppColors.darkColors.onSurface);
      expect(theme.colors.primary, AppColors.darkColors.primary);
      expect(theme.colors.primaryForeground, AppColors.darkColors.onPrimary);
      expect(theme.colors.netSales.success, AppColors.darkColors.success);
      expect(theme.colors.netSales.warning, AppColors.darkColors.warning);
      expect(theme.colors.netSales.info, AppColors.darkColors.info);
      expect(theme.typography.body.fontFamily, AppTypography.fontFamily);
    });

    test('Forui breakpoints are aligned with NetSales responsive thresholds', () {
      final breakpoints = AppForuiThemes.lightTouch.breakpoints;

      expect(breakpoints.sm, AppBreakpoints.mobileMax);
      expect(breakpoints.md, AppBreakpoints.tabletMax);
      expect(breakpoints.lg, AppBreakpoints.desktopMax);
      expect(breakpoints.xl, AppBreakpoints.desktopLargeMax);
    });

    test('resolve returns a stable cached theme for each brightness/platform pair', () {
      expect(
        AppForuiThemes.resolve(
          brightness: Brightness.light,
          platform: TargetPlatform.android,
        ),
        same(AppForuiThemes.lightTouch),
      );
      expect(
        AppForuiThemes.resolve(
          brightness: Brightness.dark,
          platform: TargetPlatform.iOS,
        ),
        same(AppForuiThemes.darkTouch),
      );
      expect(
        AppForuiThemes.resolve(
          brightness: Brightness.light,
          platform: TargetPlatform.windows,
        ),
        same(AppForuiThemes.lightDesktop),
      );
      expect(
        AppForuiThemes.resolve(
          brightness: Brightness.dark,
          platform: TargetPlatform.linux,
        ),
        same(AppForuiThemes.darkDesktop),
      );
    });
  });
}
