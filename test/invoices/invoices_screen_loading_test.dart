import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/invoices/domain/entities/invoice_entity.dart';
import 'package:netsales/features/invoices/domain/repositories/invoice_repository.dart';
import 'package:netsales/features/invoices/domain/usecases/get_network_invoices_use_case.dart';
import 'package:netsales/features/invoices/presentation/controllers/base_invoices_controller.dart';
import 'package:netsales/features/invoices/presentation/controllers/network_invoices_controller.dart';
import 'package:netsales/features/invoices/presentation/screens/invoices_screen.dart';
import 'package:netsales/features/invoices/presentation/widgets/invoice_card.dart';
import 'package:netsales/widgets/cards/custom_executive_transaction_card_skeleton.dart';

class _InvoiceRepository implements InvoiceRepository {
  final Completer<PaginatedList<InvoiceEntity>> pendingResult = Completer();

  @override
  Future<PaginatedList<InvoiceEntity>> getInvoices({
    int? networkId,
    int? posId,
    String? saleType,
    String? paymentStatus,
    String? search,
    String? fromDate,
    String? toDate,
    String? cursor,
    int? perPage,
  }) {
    return pendingResult.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(Get.reset);

  testWidgets(
    'clears previous invoices and shows the shared skeleton while refresh is pending',
    (tester) async {
      final repository = _InvoiceRepository();
      final controller = NetworkInvoicesController(
        getNetworkInvoicesUseCase: GetNetworkInvoicesUseCase(repository),
      );
      controller.invoices.add(
        const InvoiceEntity(
          invoiceId: 1,
          networkId: 1,
          posId: 2,
          invoiceTotalAmount: 1500,
        ),
      );
      Get.put<BaseInvoicesController>(controller);
      expect(controller.isLoading.value, isTrue);
      expect(controller.invoices, isEmpty);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) => GetMaterialApp(
            theme: AppThemes.light,
            darkTheme: AppThemes.dark,
            home: const Scaffold(
              body: InvoicesScreen(embedded: true, isNetwork: true),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.byType(CustomExecutiveTransactionCardSkeleton),
        findsOneWidget,
      );
      expect(find.byType(InvoiceCard), findsNothing);

      repository.pendingResult.complete(
        PaginatedList<InvoiceEntity>(
          items: const [],
          nextCursor: null,
          prevCursor: null,
        ),
      );
      await tester.pump();
    },
  );
}
