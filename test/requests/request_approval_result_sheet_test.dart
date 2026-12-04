import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/invoices/domain/entities/invoice_entity.dart';
import 'package:netsales/features/requests/domain/entities/request_approval_result_entity.dart';
import 'package:netsales/features/requests/domain/entities/request_entity.dart';
import 'package:netsales/features/requests/presentation/widgets/request_approval_result_sheet.dart';
import 'package:netsales/widgets/document_details/custom_document_parties_card.dart';

void main() {
  testWidgets(
    'approval success sheet renders the shared parties card with request and invoice party data',
    (tester) async {
      const request = RequestEntity(
        requestId: 42,
        networkId: 1,
        posId: 7,
        requestTotalAmount: 90000,
        saleTypeRaw: 'CASH',
        saleTypeLabel: 'نقدي',
        networkName: 'شبكة النجاح',
        networkPhone: '770000001',
        networkLogo: 'https://example.com/network.png',
        posName: 'نقطة الأمل',
        posPhone: '770000007',
        posLogo: 'https://example.com/pos.png',
      );
      const invoice = InvoiceEntity(
        invoiceId: 105,
        networkId: 1,
        posId: 7,
        invoiceTotalAmount: 90000,
        paidAmount: 90000,
        remainingAmount: 0,
        saleTypeRaw: 'CASH',
        paymentStatusRaw: 'PAID',
        networkName: 'شبكة النجاح',
        networkPhoneNumber: '770000001',
        networkLogo: 'https://example.com/network.png',
        posName: 'نقطة الأمل',
        posPhoneNumber: '770000007',
        posLogo: 'https://example.com/pos.png',
      );

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            theme: AppThemes.light,
            home: Scaffold(
              body: SingleChildScrollView(
                child: RequestApprovalResultSheet(
                  result: RequestApprovalResultEntity(
                    request: request,
                    invoice: invoice,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CustomDocumentPartiesCard), findsOneWidget);
      expect(find.text('شبكة النجاح'), findsOneWidget);
      expect(find.text('نقطة الأمل'), findsOneWidget);
      expect(find.text('تم اعتماد الطلب بنجاح'), findsOneWidget);
    },
  );
}
