import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shimmer/shimmer.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/cards/custom_executive_card.dart';
import 'package:netsales/widgets/cards/custom_executive_transaction_card_skeleton.dart';
import 'package:netsales/widgets/feedback/custom_skeleton.dart';
import 'package:netsales/widgets/feedback/skeletons/custom_state_skeleton.dart';
import 'package:netsales/widgets/feedback/skeletons/custom_state_skeleton_view.dart';

void main() {
  Widget buildTestable(Widget child, Brightness brightness) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, _) => MaterialApp(
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        themeMode: brightness == Brightness.dark
            ? ThemeMode.dark
            : ThemeMode.light,
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  void configureViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
  }

  DecoratedBox decorationOf(WidgetTester tester, Finder owner) {
    return tester.widget<DecoratedBox>(
      find.descendant(of: owner, matching: find.byType(DecoratedBox)).first,
    );
  }

  testWidgets('uses gentle dedicated shimmer tokens in both themes', (
    tester,
  ) async {
    configureViewport(tester);

    for (final brightness in Brightness.values) {
      final colors = brightness == Brightness.dark
          ? AppColors.darkColors
          : AppColors.lightColors;

      await tester.pumpWidget(
        buildTestable(const CustomSkeleton.line(width: 80), brightness),
      );

      final shimmer = tester.widget<Shimmer>(find.byType(Shimmer));
      expect(shimmer.gradient.colors, contains(colors.skeletonBase));
      expect(shimmer.gradient.colors, contains(colors.skeletonHighlight));
      expect(colors.skeletonBase, isNot(colors.surfaceContainerLow));
      expect(colors.skeletonHighlight, isNot(colors.surfaceContainerLow));
      expect(
        colors.skeletonHighlight.computeLuminance(),
        greaterThan(colors.skeletonBase.computeLuminance()),
      );
    }
  });

  testWidgets('uses visibly different semantic shapes instead of one block', (
    tester,
  ) async {
    configureViewport(tester);

    await tester.pumpWidget(
      buildTestable(
        const Row(
          children: [
            CustomSkeleton.avatar(key: ValueKey('avatar'), diameter: 44),
            SizedBox(width: 8),
            CustomSkeleton.logo(key: ValueKey('logo'), size: 44),
            SizedBox(width: 8),
            Expanded(
              child: Column(
                key: ValueKey('paragraph'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomSkeleton.title(),
                  SizedBox(height: 8),
                  CustomSkeleton.value(),
                  SizedBox(height: 8),
                  CustomSkeleton.title(),
                ],
              ),
            ),
          ],
        ),
        Brightness.light,
      ),
    );

    final avatar = decorationOf(tester, find.byKey(const ValueKey('avatar')));
    final logo = decorationOf(tester, find.byKey(const ValueKey('logo')));
    final avatarDecoration = avatar.decoration as BoxDecoration;
    final logoDecoration = logo.decoration as BoxDecoration;

    expect(avatarDecoration.borderRadius, AppRadius.fullRadius);
    expect(logoDecoration.borderRadius, BorderRadius.circular(AppRadius.lg));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('paragraph')),
        matching: find.byType(DecoratedBox),
      ),
      findsNWidgets(3),
    );
  });

  testWidgets('chart and donut presets render different data silhouettes', (
    tester,
  ) async {
    configureViewport(tester);

    await tester.pumpWidget(
      buildTestable(
        const Column(
          children: [
            SizedBox(height: 140, child: CustomSkeleton.chart(height: 140)),
            SizedBox(
              width: 120,
              height: 120,
              child: CustomSkeleton.donut(diameter: 120),
            ),
          ],
        ),
        Brightness.light,
      ),
    );

    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.byType(Shimmer), findsNWidgets(2));
  });

  testWidgets(
    'transaction list mirrors the shared executive card in one shimmer scope',
    (tester) async {
      configureViewport(tester);

      await tester.pumpWidget(
        buildTestable(
          SizedBox(
            width: 340,
            child: CustomStateSkeletonView(
              recipe: const CustomStateSkeleton(
                layout: CustomStateSkeletonLayout.list,
                itemCount: 3,
              ),
              builder: (_) =>
                  const CustomExecutiveTransactionCardSkeleton(itemCount: 3),
            ),
          ),
          Brightness.light,
        ),
      );

      expect(find.byType(CustomExecutiveCard), findsNWidgets(3));
      expect(find.byType(Shimmer), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'metric card skeleton adapts to compact and standard heights without overflow',
    (tester) async {
      configureViewport(tester);

      for (final cardHeight in [76.0, 88.0, 104.0]) {
        await tester.pumpWidget(
          buildTestable(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [CustomSkeleton.metricCard(height: cardHeight)],
            ),
            Brightness.light,
          ),
        );
        await tester.pump();

        expect(
          tester.takeException(),
          isNull,
          reason: 'Metric skeleton must fit a $cardHeight logical-pixel card.',
        );
        expect(
          tester.getSize(find.byType(CustomSkeleton)).height,
          cardHeight,
        );
        expect(find.byType(Shimmer), findsOneWidget);
      }
    },
  );

  testWidgets('fills the available width when no width is supplied', (
    tester,
  ) async {
    configureViewport(tester);

    await tester.pumpWidget(
      buildTestable(
        const SizedBox(width: 240, child: CustomSkeleton.line(height: 16)),
        Brightness.light,
      ),
    );

    final placeholder = decorationOf(tester, find.byType(CustomSkeleton));
    expect(tester.getSize(find.byWidget(placeholder)).width, 240);
  });

  testWidgets('groups presets into one shimmer animation', (tester) async {
    configureViewport(tester);

    await tester.pumpWidget(
      buildTestable(
        const CustomSkeleton.group(
          child: Row(
            children: [
              CustomSkeleton.avatar(diameter: 40),
              SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomSkeleton.title(),
                    SizedBox(height: 8),
                    CustomSkeleton.value(),
                  ],
                ),
              ),
            ],
          ),
        ),
        Brightness.light,
      ),
    );

    expect(find.byType(Shimmer), findsOneWidget);
  });

  testWidgets('custom state list uses the shared list-item preset', (
    tester,
  ) async {
    configureViewport(tester);

    await tester.pumpWidget(
      buildTestable(
        const CustomStateSkeletonView(
          recipe: CustomStateSkeleton(
            layout: CustomStateSkeletonLayout.list,
            itemCount: 4,
          ),
        ),
        Brightness.light,
      ),
    );

    expect(find.byType(Shimmer), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color ==
                AppColors.lightColors.surfaceContainerLow,
      ),
      findsNWidgets(4),
    );
  });
}
