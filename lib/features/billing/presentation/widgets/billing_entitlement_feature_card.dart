import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_resource_quota_indicator.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class BillingEntitlementFeatureCard extends StatelessWidget {
  const BillingEntitlementFeatureCard({
    required this.feature,
    super.key,
  });

  final Map<String, dynamic> feature;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final available = feature['available'] == true;
    final rawQuota = feature['quota'];
    final quota = rawQuota is Map
        ? Map<String, dynamic>.from(rawQuota)
        : const <String, dynamic>{};
    final configuredValue = feature['configured_value']?.toString();

    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  Icons.extension_outlined,
                  size: 19,
                  color: colors.onPrimaryContainer,
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: Text(
                  feature['name']?.toString() ??
                      feature['feature_key']?.toString() ??
                      'ميزة',
                  style: AppTypography.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          AppSpacing.vSm,
          CustomStatusBadge(
            label: available ? 'الميزة مفعّلة' : 'الميزة غير مفعّلة',
            tone: available ? SemanticTone.success : SemanticTone.neutral,
            icon: available
                ? Icons.check_circle_rounded
                : Icons.block_rounded,
          ),
          if (configuredValue != null && configuredValue.isNotEmpty) ...[
            AppSpacing.vSm,
            Text(
              'القيمة المحددة',
              style: AppTypography.labelSmall.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            AppSpacing.vXxs,
            Text(
              configuredValue,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (quota.isNotEmpty) ...[
            AppSpacing.vMd,
            Divider(height: 1, color: colors.outlineVariant),
            AppSpacing.vSm,
            BillingResourceQuotaIndicator(quota: quota),
          ],
        ],
      ),
    );
  }
}
