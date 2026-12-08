import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/indicators/custom_segmented_bar.dart';

Widget _harness({
  required double width,
  required bool scrollable,
}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, child) => MaterialApp(
      theme: AppThemes.light,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: CustomSegmentedBar(
                selectedIndex: 0,
                onSegmentChanged: (_) {},
                scrollable: scrollable,
                items: const [
                  CustomSegmentItem(
                    label: 'إيداع مباشر',
                    icon: Icons.south_west_rounded,
                  ),
                  CustomSegmentItem(
                    label: 'سحب مباشر',
                    icon: Icons.north_east_rounded,
                  ),
                  CustomSegmentItem(
                    label: 'تغذية من خزينة الشبكة',
                    icon: Icons.account_balance_rounded,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('scrollable mode keeps one row and exposes horizontal overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness(width: 220, scrollable: true));
    await tester.pumpAndSettle();

    final scrollableFinder = find.descendant(
      of: find.byType(CustomSegmentedBar),
      matching: find.byType(Scrollable),
    );
    expect(scrollableFinder, findsOneWidget);

    final scrollable = tester.state<ScrollableState>(scrollableFinder);
    expect(scrollable.position.axis, Axis.horizontal);
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('default mode preserves the existing equal-width layout', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness(width: 360, scrollable: false));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(CustomSegmentedBar),
        matching: find.byType(Scrollable),
      ),
      findsNothing,
    );
    expect(find.text('إيداع مباشر'), findsOneWidget);
    expect(find.text('سحب مباشر'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
