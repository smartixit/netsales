import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_breakpoints.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_account_creation_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_account_profile_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_entitlements_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_financial_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_home_overview_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_invoice_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_plan_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_statement_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_subscription_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_collection_status_options.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_financial_activity_card.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_workspace_header.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_workspace_navigation.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';

/// Composition-only content for the billing workspace.
class BillingWorkspaceContent extends StatelessWidget {
  const BillingWorkspaceContent({super.key, required this.controller});

  final BillingController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.account.value == null) {
        return const CustomStateView.loading(
          presentation: CustomStatePresentation.skeletonOnly,
          skeleton: CustomStateSkeleton(
            layout: CustomStateSkeletonLayout.list,
            itemCount: 4,
            cardHeight: 112,
          ),
        );
      }

      if (controller.errorMessage.value != null &&
          controller.account.value == null &&
          controller.accounts.isNotEmpty) {
        return CustomErrorState.boxed(
          title: 'تعذر تحميل مساحة الفوترة',
          subtitle: controller.errorMessage.value,
          onRetry: controller.load,
        );
      }

      final account = controller.account.value;
      final selectedTab = controller.activeTabIndex.value;

      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.maxContentWidth,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppBreakpoints.screenMargin(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BillingWorkspaceHeader(
                  controller: controller,
                  account: account,
                ),
                if (account != null) ...[
                  AppSpacing.vMd,
                  BillingWorkspaceNavigation(
                    controller: controller,
                    selectedIndex: selectedTab,
                  ),
                ],
                AppSpacing.vMd,
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: account == null
                        ? controller.load
                        : controller.refreshActiveTab,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(bottom: AppSpacing.xxl),
                      children: [
                        if (account == null)
                          BillingAccountCreationSection(controller: controller)
                        else if (selectedTab == 0)
                          BillingHomeOverviewSection(
                            controller: controller,
                            account: account,
                          )
                        else if (selectedTab == 1) ...[
                          BillingSubscriptionSection(controller: controller),
                          AppSpacing.vSm,
                          BillingEntitlementsSection(controller: controller),
                          AppSpacing.vSm,
                          BillingPlanSection(controller: controller),
                        ] else if (selectedTab == 2)
                          BillingInvoiceSection(controller: controller)
                        else if (selectedTab == 3) ...[
                          BillingStatementSection(controller: controller),
                          AppSpacing.vSm,
                          BillingFinancialSection(
                            title: 'المدفوعات',
                            emptyTitle: 'لا توجد مدفوعات',
                            page: controller.paymentsPage,
                            onLoadMore: controller.loadMorePayments,
                            loadMoreLabel: 'تحميل المزيد من المدفوعات',
                            itemBuilder: (payment) =>
                                BillingFinancialActivityCard(
                                  reference: payment.paymentReference,
                                  status: payment.status,
                                  statusLabel: payment.statusLabel,
                                  amount: payment.amount,
                                  currencyCode: payment.currency.code,
                                  decimalPlaces: payment.currency.decimalPlaces,
                                  metadata: [
                                    if (payment.invoiceNumber != null)
                                      'الفاتورة: ${payment.invoiceNumber}',
                                    if (payment.paymentMethod != null)
                                      payment.paymentMethod!.name,
                                    if (payment.externalReference?.isNotEmpty ==
                                        true)
                                      'مرجع التحويل: ${payment.externalReference}',
                                    if (payment.receivedAt != null)
                                      'تاريخ الاستلام: ${payment.receivedAt}',
                                    if (payment.verifiedAt != null)
                                      'تاريخ الاعتماد: ${payment.verifiedAt}',
                                  ],
                                ),
                            filterState: controller.paymentsFilter,
                            statusOptions: BillingCollectionStatusOptions.build(
                              controller.paymentsFilter.statusValues,
                            ),
                            onSearchChanged: controller.searchPayments,
                            onStatusChanged: controller.setPaymentStatus,
                            onRefresh: controller.refreshPayments,
                            searchHint:
                                'ابحث بمرجع الدفعة أو مرجع التحويل أو الفاتورة',
                          ),
                          AppSpacing.vSm,
                          BillingFinancialSection(
                            title: 'الإشعارات الدائنة',
                            emptyTitle: 'لا توجد إشعارات دائنة',
                            page: controller.creditNotesPage,
                            onLoadMore: controller.loadMoreCreditNotes,
                            loadMoreLabel: 'تحميل المزيد من الإشعارات الدائنة',
                            itemBuilder: (creditNote) =>
                                BillingFinancialActivityCard(
                                  reference: creditNote.creditNoteNumber,
                                  status: creditNote.status,
                                  amount: creditNote.total ?? '—',
                                  currencyCode: creditNote.currency?.code,
                                  decimalPlaces:
                                      creditNote.currency?.decimalPlaces ?? 2,
                                  metadata: [
                                    if (creditNote.invoiceNumber != null)
                                      'الفاتورة: ${creditNote.invoiceNumber}',
                                    if (creditNote.reason?.isNotEmpty == true)
                                      creditNote.reason!,
                                    if (creditNote.issuedAt != null)
                                      'تاريخ الإصدار: ${creditNote.issuedAt}',
                                  ],
                                ),
                            filterState: controller.creditNotesFilter,
                            statusOptions: BillingCollectionStatusOptions.build(
                              controller.creditNotesFilter.statusValues,
                            ),
                            onSearchChanged: controller.searchCreditNotes,
                            onStatusChanged: controller.setCreditNoteStatus,
                            onRefresh: controller.refreshCreditNotes,
                            searchHint: 'ابحث برقم الإشعار أو سببه',
                          ),
                          AppSpacing.vSm,
                          BillingFinancialSection(
                            title: 'الاستردادات',
                            emptyTitle: 'لا توجد استردادات',
                            page: controller.refundsPage,
                            onLoadMore: controller.loadMoreRefunds,
                            loadMoreLabel: 'تحميل المزيد من الاستردادات',
                            itemBuilder: (refund) =>
                                BillingFinancialActivityCard(
                                  reference: refund.refundReference,
                                  status: refund.status,
                                  amount: refund.amount,
                                  currencyCode: refund.currency.code,
                                  decimalPlaces: refund.currency.decimalPlaces,
                                  metadata: [
                                    if (refund.paymentReference != null)
                                      'مرجع الدفعة: ${refund.paymentReference}',
                                    if (refund.invoiceNumber != null)
                                      'الفاتورة: ${refund.invoiceNumber}',
                                    if (refund.creditNoteNumber != null)
                                      'الإشعار الدائن: ${refund.creditNoteNumber}',
                                    if (refund.reason?.isNotEmpty == true)
                                      refund.reason!,
                                    if (refund.processedAt != null)
                                      'تاريخ المعالجة: ${refund.processedAt}',
                                  ],
                                ),
                            filterState: controller.refundsFilter,
                            statusOptions: BillingCollectionStatusOptions.build(
                              controller.refundsFilter.statusValues,
                            ),
                            onSearchChanged: controller.searchRefunds,
                            onStatusChanged: controller.setRefundStatus,
                            onRefresh: controller.refreshRefunds,
                            searchHint: 'ابحث بمرجع الاسترداد أو سببه',
                          ),
                        ] else
                          BillingAccountProfileSection(
                            controller: controller,
                            account: account,
                          ),
                        if (controller.errorMessage.value != null &&
                            account != null)
                          CustomErrorState.compact(
                            title: 'تعذر إكمال العملية',
                            subtitle: controller.errorMessage.value,
                            onRetry: controller.loadAccountData,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
