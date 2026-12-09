import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/presentation/enums/enum_presentation.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/cards/custom_executive_transaction_card.dart';

Widget _buildTestApp(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    minTextAdapt: true,
    builder: (context, _) => MaterialApp(
      theme: AppThemes.light,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets(
    'secondary linked-reference badge invokes its callback without opening card details',
    (tester) async {
      var badgeTapped = false;
      var detailsTapped = false;

      await tester.pumpWidget(
        _buildTestApp(
          CustomExecutiveTransactionCard(
            reference: 'REQ-2026-001',
            dateLabel: '10/12/2026',
            partyName: 'نقطة البيع',
            statusPresentation: const EnumPresentation(
              label: 'معتمد',
              tone: SemanticTone.success,
            ),
            secondaryReference: 'الفاتورة',
            onSecondaryReferenceTap: () => badgeTapped = true,
            items: const [],
            metrics: const [],
            onTap: () => detailsTapped = true,
          ),
        ),
      );

      await tester.tap(find.text('الفاتورة'));
      await tester.pumpAndSettle();

      expect(badgeTapped, isTrue);
      expect(detailsTapped, isFalse);
    },
  );
}
