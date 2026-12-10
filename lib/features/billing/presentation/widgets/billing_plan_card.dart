import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_price_entity.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_plan_price_option_tile.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/dividers/custom_divider.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';

class BillingPlanCard extends StatelessWidget {
  const BillingPlanCard({
    required this.plan,
    required this.currencyId,
    required this.isMutating,
    required this.onSelectPrice,
    super.key,
  });

  final BillingPlanEntity plan;
  final int? currencyId;
  final bool isMutating;
  final ValueChanged<int> onSelectPrice;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final List<BillingPlanPriceEntity> prices = plan.isActive
        ? plan.prices
            .where(
              (price) =>
                  price.isActive &&
                  currencyId != null &&
                  price.currency.currencyId == currencyId,
            )
            .toList(growable: false)
        : const <BillingPlanPriceEntity>[];
    final features = plan.features;

    return CustomSurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        plan.name,
                        style: AppTypography.titleMedium,
                      ),
                    ),
                    CustomStatusBadge(
                      label: plan.isActive ? 'منشورة' : 'غير نشطة',
                      tone: plan.isActive
                          ? SemanticTone.success
                          : SemanticTone.neutral,
                    ),
                  ],
                ),
                if ((plan.description ?? '').trim().isNotEmpty) ...[
                  AppSpacing.vXs,
                  Text(
                    plan.description!,
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
                if (plan.versionNumber != null) ...[
                  AppSpacing.vSm,
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: AppRadius.fullRadius,
                    ),
                    child: Text(
                      'الإصدار ${plan.versionNumber}',
                      style: AppTypography.labelSmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
                if (features.isNotEmpty) ...[
                  AppSpacing.vMd,
                  Text('مزايا الخطة', style: AppTypography.labelMedium),
                  AppSpacing.vXs,
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final feature in features)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer.withValues(
                              alpha: 0.48,
                            ),
                            borderRadius: AppRadius.fullRadius,
                          ),
                          child: Text(
                            feature.name,
                            style: AppTypography.labelSmall.copyWith(
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const CustomDivider(extent: 1),
          if (prices.isEmpty)
            Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: CustomEmptyState.compact(
                title: currencyId == null
                    ? 'تعذر تحديد عملة حساب الفوترة'
                    : 'لا توجد أسعار منشورة بعملة هذا الحساب',
              ),
            )
          else ...[
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: AppSpacing.lg,
                top: AppSpacing.md,
                end: AppSpacing.lg,
                bottom: AppSpacing.xxs,
              ),
              child: Text(
                'اختر دورة الاشتراك',
                style: AppTypography.labelMedium.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            for (var index = 0; index < prices.length; index++) ...[
              if (index > 0) const CustomDivider(extent: 1),
              BillingPlanPriceOptionTile(
                price: prices[index],
                isMutating: isMutating,
                onSelect: onSelectPrice,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
