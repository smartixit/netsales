import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_breakpoints.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_entitlement_feature_card.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_trial_policy_summary.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';

class BillingEntitlementsSection extends StatelessWidget {
  const BillingEntitlementsSection({required this.controller, super.key});

  final BillingController controller;

  @override
  Widget build(BuildContext context) {
    final rawFeatures = controller.entitlements.value?['features'];
    final features = rawFeatures is List
        ? rawFeatures.whereType<Map<String, dynamic>>().toList(growable: false)
        : const <Map<String, dynamic>>[];
    final trial = controller.entitlements.value?['trial'];
    final columns = AppBreakpoints.columnsFor(context).clamp(1, 3).toInt();
    final colors = AppColors.of(context);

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
              Text('الاستحقاقات والمزايا', style: AppTypography.titleMedium),
              AppSpacing.vXxs,
              Text(
                'المزايا والقيم وحدود الاستخدام وفق الاشتراك الحالي.',
                style: AppTypography.bodySmall.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (features.isEmpty)
          const CustomEmptyState.compact(
            title: 'لا توجد استحقاقات متاحة للعرض',
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: features.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
              mainAxisExtent: 224,
            ),
            itemBuilder: (context, index) => BillingEntitlementFeatureCard(
              feature: features[index],
            ),
          ),
        if (trial is Map<String, dynamic>) ...[
          AppSpacing.vLg,
          BillingTrialPolicySummary(trial: trial),
        ],
      ],
    );
  }
}
