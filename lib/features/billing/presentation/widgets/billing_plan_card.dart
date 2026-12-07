import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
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

  final Map<String, dynamic> plan;
  final int? currencyId;
  final bool isMutating;
  final ValueChanged<int> onSelectPrice;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final version = plan['current_version'];
    final currentVersion = version is Map
        ? Map<String, dynamic>.from(version)
        : const <String, dynamic>{};
    final allPrices = currentVersion['prices'];
    final prices = allPrices is List && plan['is_active'] != false
        ? allPrices.whereType<Map<String, dynamic>>().where((price) {
            final rawCurrency = price['currency'];
            if (rawCurrency is! Map || price['is_active'] == false) {
              return false;
            }
            final priceCurrencyId =
                (rawCurrency['currency_id'] as num?)?.toInt();
            return currencyId != null && priceCurrencyId == currencyId;
          }).toList(growable: false)
        : const <Map<String, dynamic>>[];
    final rawFeatures = currentVersion['features'];
    final features = rawFeatures is List
        ? rawFeatures.whereType<Map<String, dynamic>>().toList(growable: false)
        : const <Map<String, dynamic>>[];
    final description = plan['description']?.toString().trim();
    final versionNumber = currentVersion['version_number']?.toString();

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
                        plan['name']?.toString() ?? 'خطة اشتراك',
                        style: AppTypography.titleMedium,
                      ),
                    ),
                    CustomStatusBadge(
                      label: plan['is_active'] == true ? 'منشورة' : 'غير نشطة',
                      tone: plan['is_active'] == true
                          ? SemanticTone.success
                          : SemanticTone.neutral,
                    ),
                  ],
                ),
                if (description != null && description.isNotEmpty) ...[
                  AppSpacing.vXs,
                  Text(
                    description,
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
                if (versionNumber != null) ...[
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
                      'الإصدار $versionNumber',
                      style: AppTypography.labelSmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
                if (features.isNotEmpty) ...[
                  AppSpacing.vMd,
                  Text(
                    'مزايا الخطة',
                    style: AppTypography.labelMedium,
                  ),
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
                            feature['name']?.toString() ??
                                feature['feature_key']?.toString() ??
                                'ميزة',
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
