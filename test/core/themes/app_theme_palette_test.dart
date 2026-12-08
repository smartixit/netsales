import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_gradients.dart';
import 'package:netsales/core/themes/app_themes.dart';

Widget _themeHarness(ThemeData Function() buildTheme) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, child) => MaterialApp(
      theme: buildTheme(),
      home: Builder(
        builder: (context) => Scaffold(
          body: DecoratedBox(
            key: const Key('executive-hero-gradient'),
            decoration: BoxDecoration(
              gradient: AppGradients.executiveHero(context),
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
}

double _contrastRatio(Color foreground, Color background) {
  final foregroundLuminance = foreground.computeLuminance();
  final backgroundLuminance = background.computeLuminance();
  final lighter = math.max(foregroundLuminance, backgroundLuminance);
  final darker = math.min(foregroundLuminance, backgroundLuminance);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('NetSales theme palette', () {
    testWidgets('light scheme maps the approved palette and Material 3 roles', (
      tester,
    ) async {
      await tester.pumpWidget(_themeHarness(() => AppThemes.light));

      final theme = tester.widget<MaterialApp>(find.byType(MaterialApp)).theme!;
      final scheme = theme.colorScheme;
      final colors = AppColors.lightColors;

      expect(colors.primary, const Color(0xFF047857));
      expect(colors.secondary, const Color(0xFF0F766E));
      expect(colors.secondaryContainer, const Color(0xFFDCEFEB));
      expect(colors.onSecondaryContainer, const Color(0xFF14534D));

      expect(scheme.primary, colors.primary);
      expect(scheme.onPrimary, colors.onPrimary);
      expect(scheme.secondary, colors.secondary);
      expect(scheme.onSecondary, colors.onSecondary);
      expect(scheme.secondaryContainer, colors.secondaryContainer);
      expect(scheme.onSecondaryContainer, colors.onSecondaryContainer);
      expect(scheme.primaryFixed, colors.primaryFixed);
      expect(scheme.primaryFixedDim, colors.primaryFixedDim);
      expect(scheme.onPrimaryFixed, colors.onPrimaryFixed);
      expect(scheme.onPrimaryFixedVariant, colors.onPrimaryFixedVariant);
      expect(scheme.secondaryFixed, colors.secondaryFixed);
      expect(scheme.secondaryFixedDim, colors.secondaryFixedDim);
      expect(scheme.onSecondaryFixed, colors.onSecondaryFixed);
      expect(scheme.onSecondaryFixedVariant, colors.onSecondaryFixedVariant);
      expect(scheme.tertiaryFixed, colors.tertiaryFixed);
      expect(scheme.tertiaryFixedDim, colors.tertiaryFixedDim);
      expect(scheme.onTertiaryFixed, colors.onTertiaryFixed);
      expect(scheme.onTertiaryFixedVariant, colors.onTertiaryFixedVariant);
      expect(scheme.surfaceDim, colors.surfaceDim);
      expect(scheme.surfaceBright, colors.surfaceBright);
      expect(scheme.surfaceContainerLowest, colors.surfaceContainerLowest);
      expect(scheme.surfaceContainerLow, colors.surfaceContainerLow);
      expect(scheme.surfaceContainer, colors.surfaceContainer);
      expect(scheme.surfaceContainerHigh, colors.surfaceContainerHigh);
      expect(scheme.surfaceContainerHighest, colors.surfaceContainerHighest);
      expect(scheme.surfaceVariant, colors.surfaceVariant);

      for (final stop in colors.primaryGradient) {
        expect(
          _contrastRatio(colors.onPrimary, stop),
          greaterThanOrEqualTo(4.5),
        );
      }
      expect(
        _contrastRatio(colors.onSecondary, colors.secondary),
        greaterThanOrEqualTo(4.5),
      );
      for (final stop in colors.executiveHeroGradient.colors) {
        expect(
          _contrastRatio(colors.executiveHeroForeground, stop),
          greaterThanOrEqualTo(4.5),
        );
      }
      expect(
        _contrastRatio(colors.onSecondaryContainer, colors.secondaryContainer),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        colors.primaryGradient,
        const [Color(0xFF047857), Color(0xFF0F766E)],
      );
      final heroDecoration = tester
          .widget<DecoratedBox>(find.byKey(const Key('executive-hero-gradient')))
          .decoration as BoxDecoration;
      expect(
        (heroDecoration.gradient! as LinearGradient).colors,
        colors.executiveHeroGradient.colors,
      );
    });

    testWidgets('dark scheme maps the approved palette and Material 3 roles', (
      tester,
    ) async {
      await tester.pumpWidget(_themeHarness(() => AppThemes.dark));

      final theme = tester.widget<MaterialApp>(find.byType(MaterialApp)).theme!;
      final scheme = theme.colorScheme;
      final colors = AppColors.darkColors;

      expect(colors.primary, const Color(0xFF10B981));
      expect(colors.secondary, const Color(0xFF14B8A6));
      expect(colors.secondaryContainer, const Color(0xFF16443F));
      expect(colors.onSecondaryContainer, const Color(0xFFB7F3E6));

      expect(scheme.primary, colors.primary);
      expect(scheme.onPrimary, colors.onPrimary);
      expect(scheme.secondary, colors.secondary);
      expect(scheme.onSecondary, colors.onSecondary);
      expect(scheme.secondaryContainer, colors.secondaryContainer);
      expect(scheme.onSecondaryContainer, colors.onSecondaryContainer);
      expect(scheme.primaryFixed, colors.primaryFixed);
      expect(scheme.primaryFixedDim, colors.primaryFixedDim);
      expect(scheme.onPrimaryFixed, colors.onPrimaryFixed);
      expect(scheme.onPrimaryFixedVariant, colors.onPrimaryFixedVariant);
      expect(scheme.secondaryFixed, colors.secondaryFixed);
      expect(scheme.secondaryFixedDim, colors.secondaryFixedDim);
      expect(scheme.onSecondaryFixed, colors.onSecondaryFixed);
      expect(scheme.onSecondaryFixedVariant, colors.onSecondaryFixedVariant);
      expect(scheme.tertiaryFixed, colors.tertiaryFixed);
      expect(scheme.tertiaryFixedDim, colors.tertiaryFixedDim);
      expect(scheme.onTertiaryFixed, colors.onTertiaryFixed);
      expect(scheme.onTertiaryFixedVariant, colors.onTertiaryFixedVariant);
      expect(scheme.surfaceDim, colors.surfaceDim);
      expect(scheme.surfaceBright, colors.surfaceBright);
      expect(scheme.surfaceContainerLowest, colors.surfaceContainerLowest);
      expect(scheme.surfaceContainerLow, colors.surfaceContainerLow);
      expect(scheme.surfaceContainer, colors.surfaceContainer);
      expect(scheme.surfaceContainerHigh, colors.surfaceContainerHigh);
      expect(scheme.surfaceContainerHighest, colors.surfaceContainerHighest);
      expect(scheme.surfaceVariant, colors.surfaceVariant);

      for (final stop in colors.primaryGradient) {
        expect(
          _contrastRatio(colors.onPrimary, stop),
          greaterThanOrEqualTo(4.5),
        );
      }
      expect(_contrastRatio(colors.onSecondary, colors.secondary), greaterThanOrEqualTo(4.5));
      for (final stop in colors.executiveHeroGradient.colors) {
        expect(
          _contrastRatio(colors.executiveHeroForeground, stop),
          greaterThanOrEqualTo(4.5),
        );
      }
      expect(
        _contrastRatio(colors.onSecondaryContainer, colors.secondaryContainer),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        colors.primaryGradient,
        const [Color(0xFF10B981), Color(0xFF14B8A6)],
      );
      final heroDecoration = tester
          .widget<DecoratedBox>(find.byKey(const Key('executive-hero-gradient')))
          .decoration as BoxDecoration;
      expect(
        (heroDecoration.gradient! as LinearGradient).colors,
        colors.executiveHeroGradient.colors,
      );
    });
  });
}
