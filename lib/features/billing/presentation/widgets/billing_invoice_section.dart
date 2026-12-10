import 'package:flutter/material.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_entity.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_collection_status_options.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_cursor_collection_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_dialogs.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_invoice_history_card.dart';

class BillingInvoiceSection extends StatelessWidget {
  const BillingInvoiceSection({required this.controller, super.key});

  final BillingController controller;

  @override
  Widget build(BuildContext context) {
    return BillingCursorCollectionSection<BillingInvoiceEntity>(
      title: 'الفواتير',
      emptyTitle: 'لا توجد فواتير',
      page: controller.invoicesPage,
      itemBuilder: (invoice) {
        return BillingInvoiceHistoryCard(
          invoice: invoice,
          isMutating: controller.isMutating.value,
          hasPaymentMethods: controller.paymentMethods.isNotEmpty,
          onDetails: () =>
              BillingDialogs.invoiceDetails(controller, invoice.invoiceId),
          onPay: () => BillingDialogs.payInvoice(controller, invoice),
        );
      },
      onLoadMore: controller.loadMoreInvoices,
      loadMoreLabel: 'تحميل المزيد من الفواتير',
      filterState: controller.invoicesFilter,
      statusOptions: BillingCollectionStatusOptions.build(
        controller.invoicesFilter.statusValues,
      ),
      onSearchChanged: controller.searchInvoices,
      onStatusChanged: controller.setInvoiceStatus,
      onRefresh: controller.refreshInvoices,
      searchHint: 'ابحث برقم الفاتورة أو اسم الخطة',
    );
  }
}
