import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/inputs/custom_numeric_stepper.dart';

Widget _harness({
  required int value,
  required ValueChanged<int> onChanged,
  int minValue = 0,
  int? maxValue,
  bool enabled = true,
}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, child) => MaterialApp(
      theme: AppThemes.light,
      home: Scaffold(
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: Center(
            child: SizedBox(
              width: 340,
              child: CustomNumericStepper(
                value: value,
                onChanged: onChanged,
                minValue: minValue,
                maxValue: maxValue,
                unitLabel: 'ساعة',
                incrementTooltip: 'زيادة مدة النشاط ساعة واحدة',
                decrementTooltip: 'تقليل مدة النشاط ساعة واحدة',
                enabled: enabled,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('increments and decrements by the configured step', (
    tester,
  ) async {
    var nextValue = -1;

    await tester.pumpWidget(
      _harness(value: 4, onChanged: (value) => nextValue = value),
    );

    await tester.tap(find.byTooltip('زيادة مدة النشاط ساعة واحدة'));
    expect(nextValue, 5);

    await tester.tap(find.byTooltip('تقليل مدة النشاط ساعة واحدة'));
    expect(nextValue, 3);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('ساعة'), findsOneWidget);
  });

  testWidgets('respects the lower and upper bounds', (tester) async {
    var changes = 0;

    await tester.pumpWidget(
      _harness(
        value: 0,
        maxValue: 5,
        onChanged: (_) => changes++,
      ),
    );

    await tester.tap(find.byTooltip('تقليل مدة النشاط ساعة واحدة'));
    expect(changes, 0);

    await tester.pumpWidget(
      _harness(
        value: 5,
        maxValue: 5,
        onChanged: (_) => changes++,
      ),
    );

    await tester.tap(find.byTooltip('زيادة مدة النشاط ساعة واحدة'));
    expect(changes, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not emit changes while disabled', (tester) async {
    var changes = 0;

    await tester.pumpWidget(
      _harness(
        value: 2,
        onChanged: (_) => changes++,
        enabled: false,
      ),
    );

    await tester.tap(find.byTooltip('زيادة مدة النشاط ساعة واحدة'));
    await tester.tap(find.byTooltip('تقليل مدة النشاط ساعة واحدة'));

    expect(changes, 0);
    expect(tester.takeException(), isNull);
  });
}
