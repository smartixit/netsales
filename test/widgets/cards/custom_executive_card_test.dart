import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/cards/custom_executive_card.dart';
import 'package:netsales/widgets/cards/executive_card_header.dart';
import 'package:netsales/widgets/cards/executive_metrics_strip.dart';
import 'package:netsales/widgets/cards/models/executive_card_metric_data.dart';

void main() {
  Widget harness(Widget child, {double width = 375}) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, _) => MaterialApp(
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        home: Scaffold(
          body: Center(
            child: SizedBox(width: width, child: SingleChildScrollView(child: child)),
          ),
        ),
      ),
    );
  }

  testWidgets('composes arbitrary header, content, footer and tap behavior', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      harness(
        CustomExecutiveCard(
          onTap: () => tapped = true,
          header: const ExecutiveCardHeader(
            title: Text('عنوان بطاقة عام'),
            subtitle: Text('وصف مستقل عن المعاملات'),
          ),
          content: const Text('محتوى مخصص'),
          footer: const Text('إجراءات مخصصة'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('عنوان بطاقة عام'), findsOneWidget);
    expect(find.text('وصف مستقل عن المعاملات'), findsOneWidget);
    expect(find.text('محتوى مخصص'), findsOneWidget);
    expect(find.text('إجراءات مخصصة'), findsOneWidget);

    await tester.tap(find.text('محتوى مخصص'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  for (final width in [320.0, 360.0, 375.0, 430.0]) {
    testWidgets('metrics strip remains valid at ${width.toInt()}dp', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          CustomExecutiveCard(
            content: ExecutiveMetricsStrip(
              metrics: const [
                ExecutiveCardMetricData(label: 'الأول', value: '123456789'),
                ExecutiveCardMetricData(label: 'الثاني', value: 'قيمة طويلة'),
                ExecutiveCardMetricData(label: 'الثالث', value: 'قيمة ثالثة'),
                ExecutiveCardMetricData(label: 'الرابع', value: 'قيمة رابعة'),
              ],
            ),
          ),
          width: width,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('الأول'), findsOneWidget);
      expect(find.text('الرابع'), findsOneWidget);
    });
  }
}
