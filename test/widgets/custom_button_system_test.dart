import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';

Widget _harness({
  required Widget child,
  bool isDark = false,
}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, _) => MaterialApp(
      theme: AppThemes.light,
      darkTheme: AppThemes.dark,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 320,
            child: SingleChildScrollView(child: child),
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

BoxDecoration _decorationForLabel(WidgetTester tester, String label) {
  final surface = find
      .ancestor(of: find.text(label), matching: find.byType(Container))
      .first;
  return tester.widget<Container>(surface).decoration! as BoxDecoration;
}

Text _textForLabel(WidgetTester tester, String label) {
  return tester.widget<Text>(find.text(label));
}

void main() {
  group('CustomButton visual hierarchy', () {
    testWidgets('uses approved action and semantic colors in light theme', (
      tester,
    ) async {
      final colors = AppColors.lightColors;
      await tester.pumpWidget(
        _harness(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomButton.primary(text: 'Primary', onPressed: () {}),
              CustomButton.secondary(text: 'Secondary', onPressed: () {}),
              CustomButton.outline(text: 'Outline', onPressed: () {}),
              CustomButton.text(text: 'Text', onPressed: () {}),
              CustomButton.danger(text: 'Danger', onPressed: () {}),
            ],
          ),
        ),
      );

      final primary = _decorationForLabel(tester, 'Primary');
      expect(primary.gradient, isA<LinearGradient>());
      expect(
        (primary.gradient! as LinearGradient).colors,
        colors.primaryGradient,
      );
      expect(_textForLabel(tester, 'Primary').style!.color, colors.onPrimary);

      final secondary = _decorationForLabel(tester, 'Secondary');
      expect(secondary.color, colors.secondaryContainer);
      expect(
        _textForLabel(tester, 'Secondary').style!.color,
        colors.onSecondaryContainer,
      );

      final outline = _decorationForLabel(tester, 'Outline');
      expect(outline.color, Colors.transparent);
      expect(outline.border!.top.color, colors.secondary);
      expect(_textForLabel(tester, 'Outline').style!.color, colors.secondary);

      final text = _decorationForLabel(tester, 'Text');
      expect(text.color, Colors.transparent);
      expect(_textForLabel(tester, 'Text').style!.color, colors.secondary);

      final danger = _decorationForLabel(tester, 'Danger');
      expect(danger.color, colors.errorContainer);
      expect(
        _textForLabel(tester, 'Danger').style!.color,
        colors.onErrorContainer,
      );
      expect(
        _contrastRatio(colors.onErrorContainer, colors.errorContainer),
        greaterThanOrEqualTo(4.5),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('uses matching dark-theme action and secondary tokens', (
      tester,
    ) async {
      final colors = AppColors.darkColors;
      await tester.pumpWidget(
        _harness(
          isDark: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomButton.primary(text: 'Dark primary', onPressed: () {}),
              CustomButton.secondary(text: 'Dark secondary', onPressed: () {}),
              CustomButton.outline(text: 'Dark outline', onPressed: () {}),
            ],
          ),
        ),
      );

      final primary = _decorationForLabel(tester, 'Dark primary');
      expect(
        (primary.gradient! as LinearGradient).colors,
        colors.primaryGradient,
      );
      expect(
        _textForLabel(tester, 'Dark primary').style!.color,
        colors.onPrimary,
      );

      final secondary = _decorationForLabel(tester, 'Dark secondary');
      expect(secondary.color, colors.secondaryContainer);
      expect(
        _textForLabel(tester, 'Dark secondary').style!.color,
        colors.onSecondaryContainer,
      );

      final outline = _decorationForLabel(tester, 'Dark outline');
      expect(outline.border!.top.color, colors.secondary);
      expect(
        _textForLabel(tester, 'Dark outline').style!.color,
        colors.secondary,
      );
      expect(
        _contrastRatio(colors.onErrorContainer, colors.errorContainer),
        greaterThanOrEqualTo(4.5),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('styles icon, floating, and glass variants', (tester) async {
      final colors = AppColors.lightColors;
      await tester.pumpWidget(
        _harness(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomButton.icon(
                icon: Icons.more_horiz_rounded,
                tooltip: 'More actions',
                onPressed: () {},
              ),
              CustomButton.floating(
                icon: Icons.add_rounded,
                tooltip: 'Create',
                onPressed: () {},
              ),
              CustomButton.glass(
                text: 'Glass action',
                prefix: Icons.photo_outlined,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      final iconSurface = find
          .ancestor(
            of: find.byIcon(Icons.more_horiz_rounded),
            matching: find.byType(Container),
          )
          .first;
      final iconDecoration =
          tester.widget<Container>(iconSurface).decoration! as BoxDecoration;
      expect(iconDecoration.color, colors.surfaceContainer);
      expect(
        tester.widget<Icon>(find.byIcon(Icons.more_horiz_rounded)).color,
        colors.secondary,
      );

      final floatingSurface = find
          .ancestor(
            of: find.byIcon(Icons.add_rounded),
            matching: find.byType(Container),
          )
          .first;
      final floatingDecoration = tester
          .widget<Container>(floatingSurface)
          .decoration! as BoxDecoration;
      expect(
        (floatingDecoration.gradient! as LinearGradient).colors,
        colors.primaryGradient,
      );

      final glassDecoration = _decorationForLabel(tester, 'Glass action');
      expect(glassDecoration.color, Colors.white.withValues(alpha: 0.17));
      expect(_textForLabel(tester, 'Glass action').style!.color, Colors.white);
      expect(tester.takeException(), isNull);
    });

    testWidgets('preserves explicit styling for the custom variant', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomButton(
                text: 'Custom style',
                variant: AppButtonVariant.custom,
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                onPressed: () {},
              ),
              CustomButton(
                text: 'Custom disabled',
                variant: AppButtonVariant.custom,
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                enabled: false,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      expect(_decorationForLabel(tester, 'Custom style').color, Colors.indigo);
      expect(_textForLabel(tester, 'Custom style').style!.color, Colors.white);
      expect(
        _decorationForLabel(tester, 'Custom disabled').color,
        Colors.indigo,
      );
      expect(
        _textForLabel(tester, 'Custom disabled').style!.color,
        Colors.white,
      );
      final disabledOpacity = tester.widget<Opacity>(
        find
            .ancestor(
              of: find.text('Custom disabled'),
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(disabledOpacity.opacity, 0.55);
      expect(tester.takeException(), isNull);
    });

    testWidgets('backgroundColor overrides the default primary gradient', (
      tester,
    ) async {
      const background = Color(0xFF334155);
      const foreground = Color(0xFFFFFFFF);

      await tester.pumpWidget(
        _harness(
          child: CustomButton.primary(
            text: 'Custom surface',
            backgroundColor: background,
            foregroundColor: foreground,
            onPressed: () {},
          ),
        ),
      );

      final decoration = _decorationForLabel(tester, 'Custom surface');
      expect(decoration.gradient, isNull);
      expect(decoration.color, background);
      expect(_textForLabel(tester, 'Custom surface').style!.color, foreground);
    });

    testWidgets('an explicitly supplied gradient takes precedence', (
      tester,
    ) async {
      const gradient = LinearGradient(
        colors: [Color(0xFF123456), Color(0xFF654321)],
      );

      await tester.pumpWidget(
        _harness(
          child: CustomButton.primary(
            text: 'Explicit gradient',
            gradient: gradient,
            backgroundColor: Colors.red,
            onPressed: () {},
          ),
        ),
      );

      final decoration = _decorationForLabel(tester, 'Explicit gradient');
      expect(decoration.gradient, same(gradient));
      expect(decoration.color, isNull);
    });

    testWidgets('preserves textStyle color unless foregroundColor overrides', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomButton.text(
                text: 'Text style color',
                textStyle: const TextStyle(color: Colors.orange),
                onPressed: () {},
              ),
              CustomButton.text(
                text: 'Foreground priority',
                textStyle: const TextStyle(color: Colors.orange),
                foregroundColor: Colors.purple,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      expect(
        _textForLabel(tester, 'Text style color').style!.color,
        Colors.orange,
      );
      expect(
        _textForLabel(tester, 'Foreground priority').style!.color,
        Colors.purple,
      );
    });
  });

  group('CustomButton interaction states', () {
    testWidgets('exposes hover, focus, and pressed overlays and focusability', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          child: CustomButton.primary(
            text: 'Interactive',
            onPressed: () {},
          ),
        ),
      );

      final inkWell = tester.widget<InkWell>(find.byType(InkWell));
      final overlay = inkWell.overlayColor!;
      expect(inkWell.onTap, isNotNull);
      expect(inkWell.canRequestFocus, isTrue);
      expect(overlay.resolve({WidgetState.hovered}), isNotNull);
      expect(overlay.resolve({WidgetState.focused}), isNotNull);
      expect(overlay.resolve({WidgetState.pressed}), isNotNull);
      expect(overlay.resolve({WidgetState.disabled}), isNull);
    });

    testWidgets('animates its pressed scale and restores it on release', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          child: CustomButton.primary(
            text: 'Press me',
            enableFeedback: false,
            onPressed: () {},
          ),
        ),
      );

      final scaleFinder = find.ancestor(
        of: find.byType(InkWell),
        matching: find.byType(AnimatedScale),
      ).first;
      expect(tester.widget<AnimatedScale>(scaleFinder).scale, 1);

      final gesture = await tester.press(find.byType(InkWell));
      await tester.pump();
      expect(tester.widget<AnimatedScale>(scaleFinder).scale, lessThan(1));

      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.widget<AnimatedScale>(scaleFinder).scale, 1);
    });

    testWidgets('can disable press scaling without disabling the tap', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        _harness(
          child: CustomButton.primary(
            text: 'No scale',
            enableScaleAnimation: false,
            enableFeedback: false,
            onPressed: () => calls++,
          ),
        ),
      );

      final scaleFinder = find.ancestor(
        of: find.byType(InkWell),
        matching: find.byType(AnimatedScale),
      ).first;
      final gesture = await tester.press(find.byType(InkWell));
      await tester.pump();
      expect(tester.widget<AnimatedScale>(scaleFinder).scale, 1);

      await gesture.up();
      await tester.pump();
      expect(calls, 1);
    });

    testWidgets('activates from the keyboard after focus traversal', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        _harness(
          child: CustomButton.primary(
            text: 'Keyboard action',
            enableFeedback: false,
            onPressed: () => calls++,
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, isNotNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();

      expect(calls, 1);
    });

    testWidgets('respects the system reduced-motion preference', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          child: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: CustomButton.primary(
              text: 'Reduced motion',
              enableFeedback: false,
              onPressed: () {},
            ),
          ),
        ),
      );

      final scaleFinder = find.ancestor(
        of: find.byType(InkWell),
        matching: find.byType(AnimatedScale),
      ).first;
      final scale = tester.widget<AnimatedScale>(scaleFinder);
      expect(scale.scale, 1);
      expect(scale.duration, Duration.zero);
    });

    testWidgets('disabled and loading buttons do not invoke callbacks', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        _harness(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomButton.primary(
                text: 'Disabled',
                enabled: false,
                textStyle: const TextStyle(color: Colors.orange),
                onPressed: () => calls++,
              ),
              CustomButton.primary(
                text: 'Loading',
                loading: true,
                onPressed: () => calls++,
              ),
            ],
          ),
        ),
      );

      final disabled = tester.widget<InkWell>(
        find.ancestor(
          of: find.text('Disabled'),
          matching: find.byType(InkWell),
        ).first,
      );
      final loading = tester.widget<InkWell>(
        find.ancestor(
          of: find.byType(CircularProgressIndicator),
          matching: find.byType(InkWell),
        ).first,
      );

      expect(disabled.onTap, isNull);
      expect(disabled.canRequestFocus, isFalse);
      expect(loading.onTap, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.text('Disabled'));
      await tester.tap(find.byType(InkWell).last);
      expect(calls, 0);

      final disabledDecoration = _decorationForLabel(tester, 'Disabled');
      expect(disabledDecoration.gradient, isNull);
      expect(disabledDecoration.color, AppColors.lightColors.disabled);
      expect(
        _textForLabel(tester, 'Disabled').style!.color,
        AppColors.lightColors.onDisabled,
      );
    });

    testWidgets('applies explicit disabled styling to each visual variant', (
      tester,
    ) async {
      final colors = AppColors.lightColors;
      await tester.pumpWidget(
        _harness(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomButton.secondary(
                text: 'Disabled secondary',
                enabled: false,
                onPressed: () {},
              ),
              CustomButton.outline(
                text: 'Disabled outline',
                enabled: false,
                onPressed: () {},
              ),
              CustomButton.text(
                text: 'Disabled text',
                enabled: false,
                onPressed: () {},
              ),
              CustomButton.danger(
                text: 'Disabled danger',
                enabled: false,
                onPressed: () {},
              ),
              CustomButton.icon(
                icon: Icons.close_rounded,
                tooltip: 'Disabled icon',
                enabled: false,
                onPressed: () {},
              ),
              CustomButton.floating(
                icon: Icons.add_rounded,
                tooltip: 'Disabled floating',
                enabled: false,
                onPressed: () {},
              ),
              CustomButton.glass(
                text: 'Disabled glass',
                enabled: false,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      for (final inkWell in tester.widgetList<InkWell>(find.byType(InkWell))) {
        expect(inkWell.onTap, isNull);
        expect(inkWell.canRequestFocus, isFalse);
      }

      expect(
        _decorationForLabel(tester, 'Disabled secondary').color,
        colors.disabled,
      );
      expect(
        _textForLabel(tester, 'Disabled secondary').style!.color,
        colors.onDisabled,
      );

      final outline = _decorationForLabel(tester, 'Disabled outline');
      expect(outline.color, Colors.transparent);
      expect(outline.border!.top.color, colors.disabled);
      expect(
        _textForLabel(tester, 'Disabled outline').style!.color,
        colors.onDisabled,
      );

      expect(
        _decorationForLabel(tester, 'Disabled text').color,
        Colors.transparent,
      );
      expect(
        _textForLabel(tester, 'Disabled text').style!.color,
        colors.onDisabled,
      );

      expect(
        _decorationForLabel(tester, 'Disabled danger').color,
        colors.disabled,
      );
      expect(
        _textForLabel(tester, 'Disabled danger').style!.color,
        colors.onDisabled,
      );

      final icon = tester.widget<Icon>(find.byIcon(Icons.close_rounded));
      expect(icon.color, colors.onDisabled);
      final iconSurface = find
          .ancestor(
            of: find.byIcon(Icons.close_rounded),
            matching: find.byType(Container),
          )
          .first;
      expect(
        tester.widget<Container>(iconSurface).decoration!.color,
        colors.surfaceContainerLow,
      );

      final floating = tester.widget<Icon>(find.byIcon(Icons.add_rounded));
      expect(floating.color, colors.onDisabled);
      final floatingSurface = find
          .ancestor(
            of: find.byIcon(Icons.add_rounded),
            matching: find.byType(Container),
          )
          .first;
      final floatingDecoration = tester
          .widget<Container>(floatingSurface)
          .decoration! as BoxDecoration;
      expect(floatingDecoration.gradient, isNull);
      expect(floatingDecoration.color, colors.disabled);

      final glass = _decorationForLabel(tester, 'Disabled glass');
      expect(glass.color, Colors.white.withValues(alpha: 0.08));
      expect(
        _textForLabel(tester, 'Disabled glass').style!.color,
        Colors.white.withValues(alpha: 0.55),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a null callback renders a non-interactive button', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          child: CustomButton.primary(
            text: 'No callback',
            onPressed: null,
          ),
        ),
      );

      final inkWell = tester.widget<InkWell>(find.byType(InkWell));
      expect(inkWell.onTap, isNull);
      expect(inkWell.canRequestFocus, isFalse);
      expect(
        _decorationForLabel(tester, 'No callback').color,
        AppColors.lightColors.disabled,
      );
    });
  });
}
