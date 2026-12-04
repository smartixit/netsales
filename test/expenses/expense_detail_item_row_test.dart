import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/expenses/domain/entities/expense_item_entity.dart';
import 'package:netsales/features/expenses/presentation/widgets/expense_detail_item_row.dart';

void main() {
  testWidgets('renders an expense line as a compact ledger row', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, _) => MaterialApp(
          theme: AppThemes.light,
          darkTheme: AppThemes.dark,
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: ExpenseDetailItemRow(
                index: 1,
                item: ExpenseItemEntity(
                  itemId: 2,
                  expenseId: 10,
                  itemStatement: 'صيانة مولد الشبكة',
                  itemAmount: 12500,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('2'), findsOneWidget);
    expect(find.text('صيانة مولد الشبكة'), findsOneWidget);
    expect(find.text('ر.ي'), findsOneWidget);
    expect(find.text('بند صرف تشغيلي'), findsNothing);
  });
}
