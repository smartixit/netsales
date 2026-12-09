import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shimmer/shimmer.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/feedback/custom_skeleton.dart';
import 'package:netsales/widgets/feedback/skeletons/custom_state_skeleton.dart';
import 'package:netsales/widgets/feedback/skeletons/custom_state_skeleton_view.dart';

void main() {
  Widget buildTestable(Widget child, Brightness brightness) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, _) => MaterialApp(
        theme: brightness == Brightness.dark ? AppThemes.dark : AppThemes.light,
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  void configureViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
  }

  testWidgets('uses dedicated skeleton tokens in light and dark themes', (
    tester,
  ) async {
    configureViewport(tester);

    for (final brightness in Brightness.values) {
      final colors = brightness == Brightness.dark
          ? AppColors.darkColors
          : AppColors.lightColors;

      await tester.pumpWidget(
        buildTestable(const CustomSkeleton(width: 80, height: 16), brightness),
      );

      final shimmer = tester.widget<Shimmer>(find.byType(Shimmer));
      expect(shimmer.gradient.colors.first, colors.skeletonBase);
      expect(shimmer.gradient.colors[1], colors.skeletonHighlight);
      expect(shimmer.gradient.colors.last, colors.skeletonBase);
    }
  });

  testWidgets('uses standard geometry without caller-defined decoration', (
    tester,
  ) async {
    configureViewport(tester);
    await tester.pumpWidget(
      buildTestable(
        const CustomSkeleton.circle(diameter: 44),
        Brightness.light,
      ),
    );

    final placeholder = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(CustomSkeleton),
        matching: find.byType(DecoratedBox),
      ),
    );
    final decoration = placeholder.decoration as BoxDecoration;

    expect(decoration.color, AppColors.lightColors.skeletonBase);
    expect(decoration.borderRadius, AppRadius.fullRadius);
  });

  testWidgets('fills the available width when no width is supplied', (
    tester,
  ) async {
    configureViewport(tester);

    await tester.pumpWidget(
      buildTestable(
        const SizedBox(
          width: 240,
          child: CustomSkeleton(height: 16),
        ),
        Brightness.light,
      ),
    );

    final placeholder = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(CustomSkeleton),
        matching: find.byType(DecoratedBox),
      ),
    );

    expect(tester.getSize(find.byWidget(placeholder)).width, 240);
  });

  testWidgets('keeps custom skeleton builders inside the shared animation', (
    tester,
  ) async {
    configureViewport(tester);

    await tester.pumpWidget(
      buildTestable(
        CustomStateSkeletonView(
          recipe: const CustomStateSkeleton(),
          builder: (_) => const CustomSkeleton(width: 80, height: 16),
        ),
        Brightness.light,
      ),
    );

    expect(find.byType(Shimmer), findsOneWidget);
  });

  testWidgets('keeps card surface outside the animated skeleton layer', (
    tester,
  ) async {
    configureViewport(tester);
    final colors = AppColors.lightColors;

    await tester.pumpWidget(
      buildTestable(
        const CustomStateSkeletonView(
          recipe: CustomStateSkeleton(
            layout: CustomStateSkeletonLayout.list,
            itemCount: 1,
          ),
        ),
        Brightness.light,
      ),
    );

    final cardSurface = find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).color ==
              colors.surfaceContainerLow,
    );

    expect(cardSurface, findsOneWidget);
    expect(
      find.descendant(of: cardSurface, matching: find.byType(Shimmer)),
      findsOneWidget,
    );
    expect(
      find.ancestor(of: cardSurface, matching: find.byType(Shimmer)),
      findsNothing,
    );
  });
}
