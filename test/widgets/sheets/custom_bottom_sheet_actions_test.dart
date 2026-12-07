import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/membership/presentation/widgets/sheets/member_actions_sheet.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

void main() {
  testWidgets('runs a selected member action after the sheet route closes', (
    tester,
  ) async {
    var actionInvoked = false;
    var sheetWasMountedWhenActionInvoked = true;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => GetMaterialApp(
          theme: AppThemes.light,
          home: Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () {
                  unawaited(() async {
                    final selectedItem =
                        await CustomBottomSheet.show<MembershipActionSelection>(
                          title: 'إجراءات العضو',
                          child: MemberActionsSheet(
                            items: [
                              CustomBottomSheetActionItem(
                                title: 'تغيير الدور',
                                icon: Icons.manage_accounts_outlined,
                                onTap: () {
                                  sheetWasMountedWhenActionInvoked = find
                                      .byType(CustomBottomSheet)
                                      .evaluate()
                                      .isNotEmpty;
                                  actionInvoked = true;
                                },
                              ),
                            ],
                            onSelect: (selection) =>
                                Get.back<MembershipActionSelection>(
                                  result: selection,
                                ),
                          ),
                        );
                    if (selectedItem != null) {
                      await selectedItem.routeCompletion;
                      selectedItem.item.onTap();
                    }
                  }());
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
  testWidgets('does not execute a member action when the sheet is dismissed', (
    tester,
  ) async {
    var actionInvoked = false;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => GetMaterialApp(
          theme: AppThemes.light,
          home: Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () {
                  unawaited(() async {
                    final selection =
                        await CustomBottomSheet.show<
                          MembershipActionSelection
                        >(
                          title: 'إجراءات العضو',
                          child: MemberActionsSheet(
                            items: [
                              CustomBottomSheetActionItem(
                                title: 'إزالة العضو',
                                icon: Icons.person_remove_outlined,
                                isDestructive: true,
                                onTap: () => actionInvoked = true,
                              ),
                            ],
                            onSelect: (selected) =>
                                Get.back<MembershipActionSelection>(
                                  result: selected,
                                ),
                          ),
                        );

                    if (selection != null) {
                      await selection.routeCompletion;
                      selection.item.onTap();
                    }
                  }());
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

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(actionInvoked, isFalse);
    expect(find.byType(CustomBottomSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
