import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_summary_strip.dart';

void main() {
  Widget harness(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, _) => MaterialApp(
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        home: Scaffold(
          body: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
  }

  testWidgets('shows server-authoritative membership totals', (tester) async {
    await tester.pumpWidget(
      harness(
        const MembershipSummaryStrip(
          totalCount: 128,
          activeCount: 103,
          suspendedCount: 12,
          invitedCount: 13,
          hasServerSummary: true,
          isLoading: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('128'), findsOneWidget);
    expect(find.text('103'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('13'), findsOneWidget);
    expect(find.text('الإجمالي'), findsOneWidget);
    expect(
      find.text('الأعداد تخص السجلات المحمّلة في الصفحة الحالية'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('labels loaded-page counts without implying a global total', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        const MembershipSummaryStrip(
          totalCount: 20,
          activeCount: 16,
          suspendedCount: 2,
          invitedCount: 2,
          hasServerSummary: false,
          isLoading: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('المحمّل'), findsOneWidget);
    expect(
      find.text('الأعداد تخص السجلات المحمّلة في الصفحة الحالية'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
