import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';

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
                body: const ColoredBox(
                  color: Colors.red,
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        expect(scaffold.extendBodyBehindAppBar, isTrue);
        expect(find.byType(BackdropFilter), findsOneWidget);
      },
    );
  }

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
            body: const ColoredBox(
              color: Colors.red,
              child: SizedBox.expand(),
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
            body: const ColoredBox(
              color: Colors.red,
              child: SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.extendBodyBehindAppBar, isFalse);
  });
}
