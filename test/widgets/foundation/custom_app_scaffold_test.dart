import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';
import 'package:netsales/widgets/layouts/custom_refreshable_page.dart';

void main() {
  const configurations =
      <({String name, bool applyDefaultPadding, bool embedded})>[
        (
          name: 'without default content padding',
          applyDefaultPadding: false,
          embedded: false,
        ),
        (
          name: 'with default content padding',
          applyDefaultPadding: true,
          embedded: false,
        ),
        (
          name: 'in embedded mode',
          applyDefaultPadding: false,
          embedded: true,
        ),
        (
          name: 'with default content padding in embedded mode',
          applyDefaultPadding: true,
          embedded: true,
        ),
      ];

  for (final configuration in configurations) {
    testWidgets(
      'transparent generated AppBar keeps the body behind it ${configuration.name}',
      (tester) async {
        tester.view.physicalSize = const Size(750, 1624);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (context, child) => MaterialApp(
              theme: ThemeData(useMaterial3: true),
              home: CustomAppScaffold(
                appBarTitle: 'Scaffold test',
                showBackButton: false,
                useSurfaceMesh: false,
                applyDefaultContentPadding:
                    configuration.applyDefaultPadding,
                embedded: configuration.embedded,
                body: const SizedBox(
                  height: 1200,
                  child: ColoredBox(color: Colors.red),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        expect(scaffold.extendBodyBehindAppBar, isTrue);
        expect(find.byType(BackdropFilter), findsOneWidget);
        expect(
          find.byType(SingleChildScrollView),
          configuration.applyDefaultPadding ? findsOneWidget : findsNothing,
        );
      },
    );
  }

  testWidgets(
    'scaffold-managed content starts below the glass AppBar and scrolls behind it',
    (tester) async {
      tester.view.physicalSize = const Size(750, 1624);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const contentKey = ValueKey<String>('scaffold-managed-content');

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) => MaterialApp(
            theme: ThemeData(useMaterial3: true),
            home: CustomAppScaffold(
              appBarTitleWidget: const Text('Custom title widget'),
              showBackButton: false,
              useSurfaceMesh: false,
              applyDefaultContentPadding: true,
              body: SizedBox(
                key: contentKey,
                height: 1200,
                child: const ColoredBox(color: Colors.red),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final appBarRect = tester.getRect(find.byType(AppBar));
      final scrollRect = tester.getRect(find.byType(SingleChildScrollView));
      final contentRect = tester.getRect(find.byKey(contentKey));

      expect(scrollRect.top, lessThanOrEqualTo(appBarRect.top));
      expect(contentRect.top, greaterThan(appBarRect.bottom));

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -160),
      );
      await tester.pumpAndSettle();

      final scrolledContentRect = tester.getRect(find.byKey(contentKey));
      expect(scrolledContentRect.top, lessThan(appBarRect.bottom));
      expect(find.byType(BackdropFilter), findsOneWidget);
    },
  );

  testWidgets(
    'embedded tablet keeps default spacing below an extended AppBar',
    (tester) async {
      tester.view.physicalSize = const Size(1600, 2048);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const contentKey = ValueKey<String>('embedded-tablet-content');

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) => MaterialApp(
            theme: ThemeData(useMaterial3: true),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                padding: const EdgeInsets.only(top: 24),
                viewPadding: const EdgeInsets.only(top: 24),
              ),
              child: child!,
            ),
            home: CustomAppScaffold(
              appBarTitle: 'Tablet page',
              showBackButton: false,
              useSurfaceMesh: false,
              embedded: true,
              applyDefaultContentPadding: true,
              body: SizedBox(
                key: contentKey,
                height: 1200,
                child: const ColoredBox(color: Colors.red),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final appBarRect = tester.getRect(find.byType(AppBar));
      final contentRect = tester.getRect(find.byKey(contentKey));
      expect(contentRect.top, greaterThan(appBarRect.bottom));
    },
  );

  testWidgets('explicit body-behind-AppBar setting remains authoritative', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(750, 1624);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => MaterialApp(
          theme: ThemeData(useMaterial3: true),
          home: CustomAppScaffold(
            appBarTitle: 'Scaffold test',
            showBackButton: false,
            useSurfaceMesh: false,
            applyDefaultContentPadding: true,
            embedded: true,
            extendBodyBehindAppBar: false,
            body: const SizedBox(
              height: 1200,
              child: ColoredBox(color: Colors.red),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.extendBodyBehindAppBar, isFalse);
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('opaque generated AppBar does not extend the body by default', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(750, 1624);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => MaterialApp(
          theme: ThemeData(useMaterial3: true),
          home: CustomAppScaffold(
            appBarTitle: 'Scaffold test',
            showBackButton: false,
            appBarBg: Colors.white,
            useSurfaceMesh: false,
            applyDefaultContentPadding: true,
            embedded: true,
            body: const SizedBox(
              height: 1200,
              child: ColoredBox(color: Colors.red),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.extendBodyBehindAppBar, isFalse);
  });


  testWidgets(
    'scaffold passes default padding to refreshable slivers without nesting scroll views',
    (tester) async {
      tester.view.physicalSize = const Size(750, 1624);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) => MaterialApp(
            theme: ThemeData(useMaterial3: true),
            home: CustomAppScaffold(
              appBarTitle: 'SMS settings',
              showBackButton: false,
              useSurfaceMesh: false,
              applyDefaultContentPadding: true,
              body: CustomRefreshablePage.slivers(
                onRefresh: () async {},
                maxContentWidth: 720,
                slivers: [
                  SliverList.separated(
                    itemCount: 24,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) => SizedBox(
                      height: 64,
                      child: Text('SMS row $index'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(find.byType(CustomScrollView), findsOneWidget);
      expect(find.text('SMS row 0'), findsOneWidget);

      final managedSliverPadding = tester.widget<SliverPadding>(
        find.byType(SliverPadding).first,
      );
      expect(
        managedSliverPadding.padding.resolve(TextDirection.ltr).top,
        AppSpacing.appBarHeight + AppSpacing.md,
      );
      expect(tester.takeException(), isNull);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
      await tester.pumpAndSettle();

      expect(find.text('SMS row 0'), findsNothing);
      expect(find.text('SMS row 12'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

}
