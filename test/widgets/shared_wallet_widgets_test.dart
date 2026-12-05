import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/tables/custom_ledger_table.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, _) => MaterialApp(
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  group('CustomLedgerTable', () {
    testWidgets(
      'includes horizontal padding in its scrollable width and renders custom cells',
      (tester) async {
        var wasRowTapped = false;

        await tester.pumpWidget(
          buildTestApp(
            SizedBox(
              width: 300,
              child: CustomLedgerTable(
                columns: const [
                  CustomLedgerColumn(label: 'الوصف', width: 80),
                  CustomLedgerColumn(
                    label: 'القيمة',
                    width: 70,
                    alignment: TextAlign.end,
                  ),
                ],
                groups: [
                  CustomLedgerGroup(
                    label: 'اليوم',
                    rows: [
                      CustomLedgerRow(
                        onTap: () => wasRowTapped = true,
                        cells: const [
                          CustomLedgerCell(
                            text: 'بيان الحركة',
                            child: Text('بيان الحركة'),
                          ),
                          CustomLedgerCell(text: '150.00'),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        final scrollView = find.descendant(
          of: find.byType(CustomLedgerTable),
          matching: find.byType(SingleChildScrollView),
        );
        final tableWidth = tester.widgetList<SizedBox>(
          find.descendant(
            of: scrollView,
            matching: find.byType(SizedBox),
          ),
        ).first.width;

        expect(tableWidth, 150 + (AppSpacing.sm * 2));
        expect(find.text('بيان الحركة'), findsOneWidget);
        expect(find.text('150.00'), findsOneWidget);

        await tester.tap(find.text('150.00'));
        expect(wasRowTapped, isTrue);
      },
    );
  });

  group('CustomButton.glass', () {
    testWidgets('renders the frosted surface and invokes its callback', (
      tester,
    ) async {
      var wasPressed = false;

      await tester.pumpWidget(
        buildTestApp(
          CustomButton.glass(
            text: 'إضافة سجل',
            prefix: Icons.add_rounded,
            tooltip: 'إضافة سجل جديد',
            onPressed: () => wasPressed = true,
          ),
        ),
      );

      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.byTooltip('إضافة سجل جديد'), findsOneWidget);

      await tester.tap(find.text('إضافة سجل'));
      await tester.pumpAndSettle();

      expect(wasPressed, isTrue);
    });

    testWidgets('keeps a custom child content-sized instead of forcing an icon square', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          CustomButton.glass(
            child: const Text('محتوى مخصص'),
            onPressed: () {},
          ),
        ),
      );

      expect(find.text('محتوى مخصص'), findsOneWidget);
      final button = tester.widget<CustomButton>(
        find.byType(CustomButton),
      );
      final buttonSize = tester.getSize(find.byType(AnimatedOpacity));
      expect(button.variant, AppButtonVariant.glass);
      expect(buttonSize.width, greaterThan(buttonSize.height));
    });
  });
}
