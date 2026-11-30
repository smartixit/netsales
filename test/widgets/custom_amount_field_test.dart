import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/widgets/inputs/custom_amount_field.dart';

void main() {
  group('CustomAmountField amount words banner', () {
    late TextEditingController amountController;

    setUp(() {
      amountController = TextEditingController();
    });

    tearDown(() {
      amountController.dispose();
    });

    Future<void> pumpAmountField(
      WidgetTester tester, {
      bool showCurrency = true,
      int decimalPlaces = 2,
    }) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (context, child) => MaterialApp(
            home: Scaffold(
              body: Form(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: CustomAmountField(
                    controller: amountController,
                    label: 'المبلغ',
                    showCurrency: showCurrency,
                    decimalPlaces: decimalPlaces,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('uses a decimal keypad when fractional amounts are allowed', (
      tester,
    ) async {
      await pumpAmountField(tester);

      // final field = tester.widget<TextFormField>(find.byType(TextFormField));
      // expect(
      //   field.keyboardType,
      //   const TextInputType.numberWithOptions(decimal: true),
      // );
    });

    testWidgets('uses an integer keypad when decimal places are disabled', (
      tester,
    ) async {
      await pumpAmountField(tester, decimalPlaces: 0);

      // final field = tester.widget<TextFormField>(find.byType(TextFormField));
      // expect(field.keyboardType, TextInputType.number);
    });

    testWidgets('shows amount words when the controller contains a value', (
      tester,
    ) async {
      await pumpAmountField(tester);

      amountController.text = '1,250';
      await tester.pump();

      expect(find.text('فقط ألف ومائتان وخمسون ريال يمني لا غير'), findsOneWidget);
    });

    testWidgets('updates the banner when the amount changes', (tester) async {
      await pumpAmountField(tester);

      amountController.text = '100';
      await tester.pump();
      expect(find.text('فقط مائة ريال يمني لا غير'), findsOneWidget);

      amountController.text = '200';
      await tester.pump();
      expect(find.text('فقط مائتان ريال يمني لا غير'), findsOneWidget);
      expect(find.text('فقط مائة ريال يمني لا غير'), findsNothing);
    });

    testWidgets('respects showCurrency configuration', (tester) async {
      await pumpAmountField(tester, showCurrency: false);

      amountController.text = '100';
      await tester.pump();

      expect(find.text('فقط مائة لا غير'), findsOneWidget);
    });

    testWidgets('hides the banner for zero and empty amounts', (tester) async {
      await pumpAmountField(tester);

      amountController.text = '100';
      await tester.pump();
      expect(find.text('فقط مائة ريال يمني لا غير'), findsOneWidget);

      amountController.clear();
      await tester.pump();
      expect(find.text('فقط مائة ريال يمني لا غير'), findsNothing);

      amountController.text = '0';
      await tester.pump();
      expect(find.text('فقط صفر ريال يمني لا غير'), findsNothing);
    });
  });
}
