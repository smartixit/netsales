import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/widgets/document_details/document_package_item_card.dart';

Widget _wrap(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(child: child),
      ),
    ),
  );
}

DocumentPackageItemCard _card({required bool? isCustomDiscount}) {
  return DocumentPackageItemCard(
    index: 0,
    title: 'باقة الاختبار',
    totalAmount: 900,
    voucherCount: 1,
    formattedSheetsCount: '1',
    sheetDescription: 'ورقة واحدة',
    sheetSize: 100,
    voucherPrice: 1000,
    hasDiscount: true,
    itemDiscount: 100,
    isCustomDiscount: isCustomDiscount,
    isExpanded: true,
  );
}

void main() {
  group('DocumentPackageItemCard discount origin labels', () {
    testWidgets('labels a POS-specific discount as custom', (tester) async {
      await tester.pumpWidget(_wrap(_card(isCustomDiscount: true)));
      await tester.pumpAndSettle();

      expect(find.textContaining('خصم خاص'), findsOneWidget);
      expect(find.text('الخصم الخاص الممنوح (مخصص لنقطتك)'), findsOneWidget);
      expect(find.textContaining('خصم تعاقدي'), findsNothing);
    });

    testWidgets('labels a package default discount as contractual', (tester) async {
      await tester.pumpWidget(_wrap(_card(isCustomDiscount: false)));
      await tester.pumpAndSettle();

      expect(find.textContaining('خصم تعاقدي'), findsOneWidget);
      expect(find.text('الخصم الافتراضي للباقة'), findsOneWidget);
    });

    testWidgets('does not mislabel a legacy discount with unknown origin', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(_card(isCustomDiscount: null)));
      await tester.pumpAndSettle();

      expect(find.textContaining('خصم مسجل'), findsNWidgets(2));
      expect(find.text('خصم مسجل (مصدره غير متاح)'), findsOneWidget);
      expect(find.textContaining('خصم تعاقدي'), findsNothing);
    });
  });
}
