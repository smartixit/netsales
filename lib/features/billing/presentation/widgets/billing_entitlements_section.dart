import 'package:flutter/material.dart';
import 'package:netsales/core/themes/app_breakpoints.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_entitlement_feature_card.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';

class BillingEntitlementsSection extends StatelessWidget {
  const BillingEntitlementsSection({required this.controller, super.key});

  final BillingController controller;

  @override
  Widget build(BuildContext context) {
    final entitlements = controller.entitlements.value;
    final features = entitlements?.features ?? const [];
    final trial = entitlements?.trial;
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
            itemBuilder: (context, index) =>
                BillingEntitlementFeatureCard(feature: features[index]),
          ),
        if (trial != null) ...[
          AppSpacing.vLg,
          CustomSurfaceCard(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('سياسة الفترة التجريبية', style: AppTypography.titleSmall),
                AppSpacing.vXs,
                CustomStatusBadge.fromPresentation(
                  EnumPresentationRegistry.resolveBillingTrialEntitlementMode(
                    trial.entitlementMode,
                  ),
                ),
                if (trial.durationValue != null) ...[
                  AppSpacing.vXs,
                  Text(
                    'المدة: ${trial.durationValue} ${trial.durationUnit.wireValue.isEmpty ? 'حسب سياسة الخادم' : trial.durationUnit.wireValue}',
                    style: AppTypography.bodySmall,
                  ),
                ],
                if (trial.status != null) ...[
                  AppSpacing.vXs,
                  CustomStatusBadge.fromPresentation(
                    EnumPresentationRegistry.resolveBillingStatus(
                      trial.status!,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
