import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_statement_currency_card.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';

class BillingStatementSection extends StatelessWidget {
  const BillingStatementSection({required this.controller, super.key});

  final BillingController controller;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Obx(() {
      final statement = controller.statementData.value;
      final rawBalances = statement?['balances_by_currency'];
      final balances = rawBalances is List
          ? rawBalances
                .whereType<Map<String, dynamic>>()
                .toList(growable: false)
          : const <Map<String, dynamic>>[];
      final rawPeriod = statement?['period'];
      final period = rawPeriod is Map
          ? Map<String, dynamic>.from(rawPeriod)
          : const <String, dynamic>{};
      final from = period['from']?.toString();
      final to = period['to']?.toString();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              top: AppSpacing.lg,
              bottom: AppSpacing.md,
              start: AppSpacing.xs,
              end: AppSpacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('كشف الذمم والأرصدة', style: AppTypography.titleMedium),
                AppSpacing.vXxs,
                Text(
                  'كل عملة معروضة في رصيد مستقل دون جمع أرصدة العملات المختلفة.',
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (from != null || to != null) ...[
                  AppSpacing.vXs,
                  Text(
                    'الفترة: \${from ?? '—'} – \${to ?? '—'}',
                    style: AppTypography.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (controller.isStatementLoading.value && statement == null)
            const CustomStateView.loading(
              presentation: CustomStatePresentation.skeletonOnly,
              skeleton: CustomStateSkeleton(
                layout: CustomStateSkeletonLayout.list,
                itemCount: 2,
                cardHeight: 180,
              ),
            )
          else if (controller.statementError.value != null &&
              statement == null)
            CustomErrorState.compact(
              title: 'تعذر تحميل كشف النشاط',
              subtitle: controller.statementError.value,
              onRetry: controller.loadStatement,
            )
          else if (balances.isEmpty)
            const CustomEmptyState.compact(
              title: 'لا توجد حركة مالية مسجلة ضمن الفترة المعروضة',
            )
          else
            for (final balance in balances) ...[
              BillingStatementCurrencyCard(balance: balance),
              AppSpacing.vMd,
            ],
        ],
      );
    });
  }
}
