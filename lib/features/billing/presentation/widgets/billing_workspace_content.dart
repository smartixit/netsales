import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/themes/app_breakpoints.dart';
import 'package:netsales/core/constants/app_spacing.dart';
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
    final colors = AppColors.of(context);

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
                          BillingAccountCreationSection(
                            controller: controller,
                          )
                        else if (selectedTab == 0)
                          BillingHomeOverviewSection(
                            controller: controller,
                            account: account,
                          )
                        else if (selectedTab == 1) ...[
                          BillingSubscriptionSection(
                            controller: controller,
                          ),
                          AppSpacing.vSm,
                          BillingEntitlementsSection(
                            controller: controller,
                          ),
                          AppSpacing.vSm,
                          BillingPlanSection(
                            controller: controller,
                          ),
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
                            referenceKey: 'payment_reference',
                            fallbackTitle: 'دفعة',
                            amountKey: 'amount',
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
                            referenceKey: 'credit_note_number',
                            fallbackTitle: 'إشعار دائن',
                            amountKey: 'total',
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
                            referenceKey: 'refund_reference',
                            fallbackTitle: 'استرداد',
                            amountKey: 'amount',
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
