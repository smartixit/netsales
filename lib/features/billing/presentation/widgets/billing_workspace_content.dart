import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_breakpoints.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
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
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/indicators/custom_segmented_bar.dart';
import 'package:netsales/widgets/inputs/custom_dropdown.dart';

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
                LayoutBuilder(
                  builder: (context, constraints) {
                    final compact =
                        constraints.maxWidth < AppBreakpoints.tabletMax;
                    final pageHeading = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الفوترة والاشتراك',
                          style: AppTypography.titleLarge,
                        ),
                        AppSpacing.vXxs,
                        Text(
                          account == null
                              ? 'أنشئ حساب الفوترة لإدارة خطط شبكتك وفواتيرها.'
                              : '\${account.legalName} · \${account.accountNumber}',
                          style: AppTypography.bodySmall.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    );

                    final actions = Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CustomButton.text(
                          text: 'التقارير',
                          prefix: Icons.analytics_outlined,
                          size: AppButtonSize.small,
                          onPressed: controller.openReports,
                        ),
                        CustomButton.outline(
                          text: 'تحديث',
                          prefix: Icons.refresh_rounded,
                          size: AppButtonSize.small,
                          loading: controller.isLoading.value,
                          onPressed: controller.isLoading.value
                              ? null
                              : controller.refreshActiveTab,
                        ),
                      ],
                    );

                    final accountSelector = controller.accounts.length > 1
                        ? CustomDropdown<int>(
                            items: controller.accounts
                                .map(
                                  (billingAccount) => DropdownItem<int>(
                                    value: billingAccount.billingAccountId,
                                    child: Text(
                                      '\${billingAccount.defaultCurrency.code} · \${billingAccount.accountNumber}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(growable: false),
                            rxValue: controller.selectedAccountId,
                            onChanged: controller.selectAccount,
                            label: 'حساب الفوترة',
                            hint: 'اختر حساب الفوترة',
                          )
                        : const SizedBox.shrink();

                    if (compact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: pageHeading),
                            ],
                          ),
                          AppSpacing.vMd,
                          if (controller.accounts.length > 1)
                            accountSelector,
                          AppSpacing.vSm,
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: actions,
                          ),
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: pageHeading),
                        if (controller.accounts.length > 1) ...[
                          SizedBox(width: 280, child: accountSelector),
                          AppSpacing.hMd,
                        ],
                        actions,
                      ],
                    );
                  },
                ),
                if (account != null) ...[
                  AppSpacing.vMd,
                  CustomSurfaceCard(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    backgroundColor:
                        colors.infoContainer.withValues(alpha: 0.38),
                    borderColor: colors.info.withValues(alpha: 0.14),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 17,
                          color: colors.info,
                        ),
                        AppSpacing.hSm,
                        Expanded(
                          child: Text(
                            'كل حساب يحتفظ بأرصدته حسب عملته. طلب الدفع قيد المراجعة لا يُحتسب مدفوعاً قبل اعتماده.',
                            style: AppTypography.caption.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.vMd,
                  CustomSegmentedBar(
                    selectedIndex: selectedTab,
                    onSegmentChanged: controller.selectWorkspaceTab,
                    compact: true,
                    items: const [
                      CustomSegmentItem(
                        label: 'الرئيسية',
                        icon: Icons.grid_view_rounded,
                      ),
                      CustomSegmentItem(
                        label: 'اشتراكي',
                        icon: Icons.workspace_premium_outlined,
                      ),
                      CustomSegmentItem(
                        label: 'الفواتير',
                        icon: Icons.receipt_long_outlined,
                      ),
                      CustomSegmentItem(
                        label: 'النشاط',
                        icon: Icons.account_balance_wallet_outlined,
                      ),
                      CustomSegmentItem(
                        label: 'حسابي',
                        icon: Icons.business_outlined,
                      ),
                    ],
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
