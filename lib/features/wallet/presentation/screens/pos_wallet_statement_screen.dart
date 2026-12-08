import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/wallet/presentation/controllers/pos_wallet_statement_controller.dart';
import 'package:netsales/features/wallet/presentation/widgets/ledger_view_mode_toggle.dart';
import 'package:netsales/features/wallet/presentation/widgets/pos_wallet_filter_ribbon.dart';
import 'package:netsales/features/wallet/presentation/widgets/pos_wallet_hero_card.dart';
import 'package:netsales/features/wallet/presentation/widgets/pos_wallet_credit_limit_management_tile.dart';
import 'package:netsales/features/wallet/presentation/widgets/pos_wallet_ledger_tile.dart';
import 'package:netsales/features/wallet/presentation/widgets/pos_wallet_purchasing_power_gauge.dart';
import 'package:netsales/features/wallet/presentation/widgets/pos_wallet_record_sheet.dart';
import 'package:netsales/features/wallet/presentation/widgets/wallet_report_sheet.dart';
import 'package:netsales/features/wallet/presentation/widgets/wallet_ledger_detail_sheet.dart';
import 'package:netsales/features/wallet/presentation/widgets/wallet_ledger_table.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';
import 'package:netsales/widgets/layouts/custom_refreshable_page.dart';
import 'package:netsales/widgets/lists/custom_cursor_load_more.dart';

/// شاشة حساب نقطة البيع وسجل حركاته بأسلوب قيد التنفيذي الفاخر.
class PosWalletStatementScreen extends GetView<PosWalletStatementController> {
  const PosWalletStatementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return CustomAppScaffold(
      appBarTitle: 'محفظة نقطة البيع',
      showBackButton: true,
      applyDefaultContentPadding: true,
      body: CustomRefreshablePage.slivers(
        onLoadMore: controller.loadMoreLogs,
        hasMorePredicate: () =>
            controller.hasMore.value &&
            !controller.isLoadingMore.value &&
            controller.loadMoreError.value == null,
        onRefresh: () => controller.loadWalletAndLogs(isRefresh: true),
        maxContentWidth: 760,
        slivers: [
          // Wallet summary has its own reactive boundary. Ledger updates do
          // not rebuild the hero card or the surrounding page.
          Obx(() {
            if (controller.isLoading.value) {
              return const SliverToBoxAdapter(
                child: CustomStateView.loading(
                  presentation: CustomStatePresentation.skeletonOnly,
                  skeleton: CustomStateSkeleton(
                    layout: CustomStateSkeletonLayout.list,
                    itemCount: 4,
                  ),
                ),
              );
            }

            if (controller.errorMessage.value != null &&
                controller.wallet.value == null) {
              return SliverToBoxAdapter(
                child: CustomStateView.error(
                  title: 'تعذر تحميل بيانات المحفظة',
                  subtitle: controller.errorMessage.value,
                  actionLabel: 'إعادة المحاولة',
                  onAction: () => controller.loadWalletAndLogs(),
                ),
              );
            }

            final wallet = controller.wallet.value;
            if (wallet == null) {
              return const SliverToBoxAdapter(
                child: CustomStateView.empty(
                  title: 'لم يتم العثور على المحفظة',
                  subtitle: 'لا تتوفر بيانات حساب نقطة البيع المطلوب.',
                ),
              );
            }

            return SliverMainAxisGroup(
              slivers: [
                if (controller.errorMessage.value != null)
                  SliverToBoxAdapter(
                    child: CustomStateView.error(
                      title: 'تعذر تحديث بيانات المحفظة',
                      subtitle: controller.errorMessage.value,
                      actionLabel: 'إعادة المحاولة',
                      onAction: () =>
                          controller.loadWalletAndLogs(isRefresh: true),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PosWalletHeroCard(
                        wallet: wallet,
                        isBalanceHidden: controller.isBalanceHidden.value,
                        onToggleVisibility: controller.toggleBalanceVisibility,
                        onRefresh: () =>
                            controller.loadWalletAndLogs(isRefresh: true),
                        isRefreshing: controller.isRefreshingWallet.value,
                        onReport:
                            PermissionService.to.can(
                              AppPermissions.posWalletsReport,
                            )
                            ? () => WalletReportSheet.showPos(context, wallet)
                            : null,
                        onAddRecord:
                            (PermissionService.to.can(
                                  AppPermissions.posWalletsDeposit,
                                ) ||
                                PermissionService.to.can(
                                  AppPermissions.posWalletsWithdraw,
                                ) ||
                                PermissionService.to.can(
                                  AppPermissions.posWalletsTransferFromNetwork,
                                ))
                            ? () =>
                                  PosWalletRecordSheet.show(context, controller)
                            : null,
                      ),
                      AppSpacing.vMd,
                      if (controller.canManageCreditLimit) ...[
                        PosWalletCreditLimitManagementTile(
                          controller: controller,
                        ),
                        AppSpacing.vMd,
                      ],
                      PosWalletPurchasingPowerGauge(wallet: wallet),
                      AppSpacing.vLg,
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'سجل الحركات',
                                  style: AppTypography.titleMedium.copyWith(
                                    color: colors.onSurface,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'اضغط على أي حركة لعرض تفاصيل الرصيد قبل وبعد',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          LedgerViewModeToggle(
                            isTableView: controller.isTableView.value,
                            onChanged: controller.setTableView,
                          ),
                        ],
                      ),
                      AppSpacing.vSm,
                      PosWalletFilterRibbon(
                        controller: controller,
                        resultsCount: controller.logs.length,
                      ),
                      AppSpacing.vMd,
                    ],
                  ),
                ),
              ],
            );
          }),
          // Ledger state is isolated from wallet-summary loading and refresh.
          Obx(() {
            if (controller.wallet.value == null) {
              return const SliverToBoxAdapter(child: SizedBox.shrink());
            }

            if (controller.isLoadingLogs.value) {
              return const SliverToBoxAdapter(
                child: CustomStateView.loading(
                  presentation: CustomStatePresentation.skeletonOnly,
                  skeleton: CustomStateSkeleton(
                    layout: CustomStateSkeletonLayout.list,
                    itemCount: 3,
                    cardHeight: 76,
                  ),
                ),
              );
            }

            if (controller.logsError.value != null &&
                !controller.isPreservingLogs.value) {
              return SliverToBoxAdapter(
                child: CustomStateView.error(
                  title: 'تعذر تحميل سجلات المحفظة',
                  subtitle: controller.logsError.value,
                  actionLabel: 'إعادة المحاولة',
                  onAction: () => controller.loadLogs(refresh: true),
                ),
              );
            }

            if (controller.logs.isEmpty) {
              return const SliverToBoxAdapter(
                child: CustomStateView.empty(
                  title: 'لا توجد حركات مسجلة',
                  subtitle: 'لم يتم العثور على أي حركات تطابق معايير التصفية الحالية.',
                ),
              );
            }

            return SliverMainAxisGroup(
              slivers: [
                if (controller.isRefreshingLogs.value)
                  const SliverToBoxAdapter(
                    child: CustomStateView.loading(
                      presentation: CustomStatePresentation.skeletonOnly,
                      skeleton: CustomStateSkeleton(
                        layout: CustomStateSkeletonLayout.list,
                        itemCount: 2,
                        cardHeight: 68,
                      ),
                    ),
                  ),
                if (controller.logsError.value != null)
                  SliverToBoxAdapter(
                    child: CustomStateView.error(
                      title: 'تعذر تحديث دفتر الأستاذ',
                      subtitle:
                          'نعرض آخر السجلات المحملة دون إخفائها. ${controller.logsError.value}',
                      actionLabel: 'إعادة المحاولة',
                      onAction: () => controller.loadLogs(
                        refresh: true,
                        preserveExisting: true,
                      ),
                    ),
                  ),
                if (controller.isTableView.value)
                  SliverToBoxAdapter(
                    child: WalletLedgerTable(
                      groupedLogs: controller.groupedLogs,
                      onTapLog: (log) =>
                          WalletLedgerDetailSheet.show(context, log),
                    ),
                  )
                else
                  SliverList.separated(
                    itemCount: controller.logs.length,
                    separatorBuilder: (_, _) => AppSpacing.vSm,
                    itemBuilder: (context, index) {
                      final log = controller.logs[index];
                      return PosWalletLedgerTile(
                        key: ValueKey(log.logId),
                        log: log,
                        onTap: () =>
                            WalletLedgerDetailSheet.show(context, log),
                      );
                    },
                  ),
                if (controller.logs.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: AppSpacing.md),
                      child: CustomCursorLoadMore(
                        hasMore:
                            controller.hasMore.value &&
                            !controller.isPreservingLogs.value,
                        isLoading: controller.isLoadingMore.value,
                        error: controller.loadMoreError.value,
                        onPressed: controller.loadMoreLogs,
                      ),
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
