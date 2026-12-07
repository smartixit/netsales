import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/wallet/presentation/controllers/pos_wallet_statement_controller.dart';
import 'package:netsales/features/wallet/presentation/widgets/pos_wallet_filter_ribbon.dart';
import 'package:netsales/features/wallet/presentation/widgets/pos_wallet_hero_card.dart';
import 'package:netsales/features/wallet/presentation/widgets/pos_wallet_credit_limit_management_tile.dart';
import 'package:netsales/features/wallet/presentation/widgets/pos_wallet_ledger_tile.dart';
import 'package:netsales/features/wallet/presentation/widgets/pos_wallet_purchasing_power_gauge.dart';
import 'package:netsales/features/wallet/presentation/widgets/pos_wallet_record_sheet.dart';
import 'package:netsales/features/wallet/presentation/widgets/wallet_report_sheet.dart';
import 'package:netsales/features/wallet/presentation/widgets/wallet_info_section.dart';
import 'package:netsales/features/wallet/presentation/widgets/wallet_kpi_grid.dart';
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
          Obx(() {
            if (controller.isLoading.value) {
              return const SliverToBoxAdapter(
                child: CustomStateView.loading(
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

            final isTableView = controller.isTableView.value;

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
                      WalletKpiGrid(
                        items: [
                          if (wallet.creditLimit != null)
                            WalletKpiItem(
                              label: 'السقف الائتماني',
                              amount: wallet.creditLimit!,
                              currency: wallet.currencyCode,
                              icon: Icons.credit_score_rounded,
                              accentColor: colors.secondary,
                            ),
                          WalletKpiItem(
                            label: 'القدرة الشرائية',
                            amount: wallet.totalPurchasingPower,
                            currency: wallet.currencyCode,
                            icon: Icons.bolt_rounded,
                            accentColor: colors.primary,
                          ),
                          WalletKpiItem(
                            label: 'الحركات المحملة',
                            valueText: '${controller.logs.length}',
                            icon: Icons.receipt_long_rounded,
                            accentColor: colors.secondary,
                          ),
                        ],
                      ),
                      AppSpacing.vMd,
                      if (controller.canManageCreditLimit) ...[
                        PosWalletCreditLimitManagementTile(
                          controller: controller,
                        ),
                        AppSpacing.vMd,
                      ],
                      PosWalletPurchasingPowerGauge(wallet: wallet),
                      AppSpacing.vMd,
                      PosWalletInfoSection(wallet: wallet),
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
                          _LedgerViewModeToggle(
                            isTableView: isTableView,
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
                if (controller.isLoadingLogs.value)
                  const SliverToBoxAdapter(
                    child: CustomStateView.loading(
                      presentation: CustomStatePresentation.skeletonOnly,
                      skeleton: CustomStateSkeleton(
                        layout: CustomStateSkeletonLayout.list,
                        itemCount: 3,
                        cardHeight: 76,
                      ),
                    ),
                  )
                else if (controller.logsError.value != null &&
                    controller.logs.isEmpty)
                  SliverToBoxAdapter(
                    child: CustomStateView.error(
                      title: 'تعذر تحميل سجلات المحفظة',
                      subtitle: controller.logsError.value,
                      actionLabel: 'إعادة المحاولة',
                      onAction: () => controller.loadLogs(refresh: true),
                    ),
                  )
                else if (controller.logsError.value != null)
                  SliverToBoxAdapter(
                    child: CustomStateView.error(
                      title: 'تعذر تحديث نتائج دفتر الأستاذ',
                      subtitle: controller.logsError.value,
                      actionLabel: 'إعادة المحاولة',
                      onAction: () => controller.loadLogs(refresh: true),
                    ),
                  )
                else if (controller.logs.isEmpty)
                  const SliverToBoxAdapter(
                    child: CustomStateView.empty(
                      title: 'لا توجد حركات مسجلة',
                      subtitle:
                          'لا توجد حركات تطابق معايير البحث والتصفية الحالية.',
                    ),
                  )
                else if (isTableView)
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
                        onTap: () => WalletLedgerDetailSheet.show(context, log),
                      );
                    },
                  ),
                if (controller.logs.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: AppSpacing.md),
                      child: CustomCursorLoadMore(
                        hasMore: controller.hasMore.value,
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

class _LedgerViewModeToggle extends StatelessWidget {
  const _LedgerViewModeToggle({
    required this.isTableView,
    required this.onChanged,
  });

  final bool isTableView;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleChip(
            icon: Icons.view_agenda_outlined,
            tooltip: 'عرض البطاقات',
            selected: !isTableView,
            onTap: () => onChanged(false),
          ),
          _ToggleChip(
            icon: Icons.table_chart_outlined,
            tooltip: 'عرض الجدول المحاسبي',
            selected: isTableView,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: selected ? colors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(
            icon,
            size: 17,
            color: selected ? colors.onPrimary : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
