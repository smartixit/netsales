import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/expenses/domain/entities/expense_entity.dart';
import 'package:netsales/features/expenses/domain/entities/expense_item_entity.dart';
import 'package:netsales/features/expenses/presentation/widgets/expense_card.dart';

void main() {
  Widget buildTestableWidget(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, _) => MaterialApp(
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
  }

  group('ExpenseCard Widget Tests', () {
    testWidgets('Renders ExpenseCard with references, metrics, and items', (
      tester,
    ) async {
      bool detailsCalled = false;

      final expense = ExpenseEntity(
        expenseId: 77,
        expenseUuid: 'EXP-77-TEST',
        networkId: 1,
        expenseTotalAmount: 4200.0,
        networkName: 'شبكة الواحة الذكية',
        items: const [
          ExpenseItemEntity(
            itemId: 1,
            expenseId: 77,
            itemStatement: 'صيانة كوابل ألياف ضوئية',
            itemAmount: 4200.0,
          ),
        ],
      );

      await tester.pumpWidget(
        buildTestableWidget(
          ExpenseCard(
            expense: expense,
            onDetails: () => detailsCalled = true,
            onToggleExpand: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('EXP-77-TEST'), findsWidgets);
      expect(find.text('شبكة الواحة الذكية'), findsWidgets);
      expect(find.text('مصروف تشغيلي'), findsWidgets);
      expect(find.text('تفاصيل المصروف'), findsOneWidget);

      await tester.tap(find.text('تفاصيل المصروف'));
      await tester.pumpAndSettle();

      expect(detailsCalled, isTrue);
    });

    testWidgets('keeps the collapsed expense preview concise', (tester) async {
      final expense = ExpenseEntity(
        expenseId: 88,
        expenseUuid: 'EXP-88-TEST',
        networkId: 1,
        expenseTotalAmount: 15000,
        items: const [
          ExpenseItemEntity(itemId: 1, expenseId: 88, itemStatement: 'وقود', itemAmount: 1000),
          ExpenseItemEntity(itemId: 2, expenseId: 88, itemStatement: 'صيانة', itemAmount: 2000),
          ExpenseItemEntity(itemId: 3, expenseId: 88, itemStatement: 'نقل', itemAmount: 3000),
          ExpenseItemEntity(itemId: 4, expenseId: 88, itemStatement: 'اتصالات', itemAmount: 4000),
          ExpenseItemEntity(itemId: 5, expenseId: 88, itemStatement: 'ضيافة', itemAmount: 5000),
        ],
      );

      await tester.pumpWidget(
        buildTestableWidget(
          ExpenseCard(
            expense: expense,
            onDetails: () {},
            isExpanded: false,
            onToggleExpand: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('وقود • صيانة • نقل'), findsOneWidget);
      expect(find.textContaining('و 2 بنود أخرى'), findsOneWidget);
      expect(find.text('بند صرف تشغيلي'), findsNothing);
    });
  });
}
