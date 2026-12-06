import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_breakpoints.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_entity.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_dialogs.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_overview_due_invoice_card.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_overview_quick_access.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_overview_quota_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_overview_recent_invoices.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_overview_subscription_card.dart';

/// Composition-only overview of the selected network billing account.
class BillingHomeOverviewSection extends StatelessWidget {
  const BillingHomeOverviewSection({
    required this.controller,
    required this.account,
    super.key,
  });

  final BillingController controller;
  final BillingAccountEntity account;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final subscription = controller.currentSubscription;
      final invoice = controller.outstandingInvoice;
      final rawInvoiceCurrency = invoice?['currency'];
      final invoiceCurrency = rawInvoiceCurrency is Map
          ? Map<String, dynamic>.from(rawInvoiceCurrency)
          : const <String, dynamic>{};
      final invoiceCurrencyCode =
          invoiceCurrency['code']?.toString() ?? account.defaultCurrency.code;
      final invoiceDecimalPlaces =
          (invoiceCurrency['decimal_places'] as num?)?.toInt() ??
          account.defaultCurrency.decimalPlaces;
      final invoiceId = (invoice?['invoice_id'] as num?)?.toInt();
      final quotaFeatures = controller.resourceQuotaFeatures;
      final recentInvoices = controller.invoicesPage.items
          .toList(growable: false);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final subscriptionCard = BillingOverviewSubscriptionCard(
                subscription: subscription,
                onOpenSubscription: () =>
                    controller.selectWorkspaceTab(1),
              );
              final dueInvoiceCard = BillingOverviewDueInvoiceCard(
                invoice: invoice,
                currencyCode: invoiceCurrencyCode,
                decimalPlaces: invoiceDecimalPlaces,
                canSubmitPayment:
                    controller.canSubmitOutstandingInvoicePayment,
                hasPendingPayment:
                    controller.hasPendingPaymentForOutstandingInvoice,
                hasPaymentMethods: controller.paymentMethods.isNotEmpty,
                isMutating: controller.isMutating.value,
                onDetails: invoiceId == null
                    ? null
                    : () => BillingDialogs.invoiceDetails(
                        controller,
                        invoiceId,
                      ),
                onPay: invoice == null
                    ? null
                    : () => BillingDialogs.payInvoice(controller, invoice),
              );

              if (constraints.maxWidth >= AppBreakpoints.tabletMax) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 155, child: subscriptionCard),
                    AppSpacing.hLg,
                    Expanded(flex: 85, child: dueInvoiceCard),
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  subscriptionCard,
                  AppSpacing.vMd,
                  dueInvoiceCard,
                ],
              );
            },
          ),
          AppSpacing.vXl,
          BillingOverviewQuotaSection(features: quotaFeatures),
          AppSpacing.vXl,
          LayoutBuilder(
            builder: (context, constraints) {
              final recentInvoicesSection = BillingOverviewRecentInvoices(
                controller: controller,
                invoices: recentInvoices,
              );
              final quickAccessSection = BillingOverviewQuickAccess(
                onOpenSubscriptions: () =>
                    controller.selectWorkspaceTab(1),
                onOpenInvoices: () => controller.selectWorkspaceTab(2),
                onOpenFinancialActivity: () =>
                    controller.selectWorkspaceTab(3),
                onOpenBillingAccount: () =>
                    controller.selectWorkspaceTab(4),
              );

              if (constraints.maxWidth >= AppBreakpoints.tabletMax) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 11, child: recentInvoicesSection),
                    AppSpacing.hLg,
                    Expanded(flex: 9, child: quickAccessSection),
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  recentInvoicesSection,
                  AppSpacing.vMd,
                  quickAccessSection,
                ],
              );
            },
          ),
        ],
      );
    });
  }
}
