import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';

void main() {
  testWidgets('text button resolves its theme from the widget context', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => MaterialApp(
          theme: AppThemes.light,
          home: Scaffold(
            body: Center(
              child: CustomButton.text(
                text: 'عرض التفاصيل',
                onPressed: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('عرض التفاصيل'), findsOneWidget);
  });
}
