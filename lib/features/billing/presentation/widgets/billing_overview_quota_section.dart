import 'package:flutter/material.dart';
import 'package:netsales/core/themes/app_breakpoints.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/entities/billing_entitlement_feature_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_resource_quota_entity.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_resource_quota_indicator.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class BillingOverviewQuotaSection extends StatelessWidget {
  const BillingOverviewQuotaSection({
    required this.features,
    super.key,
  });

  final List<BillingEntitlementFeatureEntity> features;

  @override
  Widget build(BuildContext context) {
    final quotaFeatures = <MapEntry<BillingEntitlementFeatureEntity,
        BillingResourceQuotaEntity>>[];
    for (final feature in features) {
      final quota = feature.quota;
      if (quota == null) continue;
      quotaFeatures.add(MapEntry(feature, quota));
    }
    if (quotaFeatures.isEmpty) return const SizedBox.shrink();

    final colors = AppColors.of(context);
    final columns = AppBreakpoints.columnsFor(context).clamp(1, 3).toInt();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.xs,
            end: AppSpacing.xs,
            bottom: AppSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'استخدام مزايا الخطة',
                      style: AppTypography.titleMedium,
                    ),
                    AppSpacing.vXxs,
                    Text(
                      'الحدود والاستخدام وفق الاستحقاقات الحالية من الخادم.',
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: quotaFeatures.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
            mainAxisExtent: 256,
          ),
          itemBuilder: (context, index) {
            final entry = quotaFeatures[index];
            final feature = entry.key;
            final quota = entry.value;

            return CustomSurfaceCard(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.data_usage_outlined,
                          size: 18,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      AppSpacing.hSm,
                      Expanded(
                        child: Text(
                          feature.name,
                          style: AppTypography.titleSmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.vMd,
                  BillingResourceQuotaIndicator(quota: quota),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
