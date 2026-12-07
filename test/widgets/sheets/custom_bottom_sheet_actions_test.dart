import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

void main() {
  testWidgets('runs the selected action only after the sheet is dismissed', (
    tester,
  ) async {
    var actionInvoked = false;
    var sheetWasMountedWhenActionInvoked = true;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => GetMaterialApp(
          theme: ThemeData.light(),
          home: Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () {
                  unawaited(
                    CustomBottomSheet.showActions<void>(
                      title: 'إجراءات العضو',
                      items: [
                        CustomBottomSheetActionItem(
                          title: 'تغيير الدور',
                          icon: Icons.manage_accounts_outlined,
                          onTap: () {
                            sheetWasMountedWhenActionInvoked =
                                find.byType(CustomBottomSheet).evaluate().isNotEmpty;
                            actionInvoked = true;
                          },
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('فتح الخيارات'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('فتح الخيارات'));
    await tester.pumpAndSettle();

    expect(find.text('تغيير الدور'), findsOneWidget);
    await tester.tap(find.text('تغيير الدور'));
    await tester.pumpAndSettle();

    expect(actionInvoked, isTrue);
    expect(sheetWasMountedWhenActionInvoked, isFalse);
    expect(find.byType(CustomBottomSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
