import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/enums/billing_status.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_entity.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/dividers/custom_divider.dart';

class BillingSubscriptionHistoryCard extends StatelessWidget {
  const BillingSubscriptionHistoryCard({
    required this.subscription,
    required this.onDetails,
    required this.onCancel,
    super.key,
  });

  final BillingSubscriptionEntity subscription;
  final VoidCallback? onDetails;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final status = BillingStatus.fromWire(subscription.status);
    final cancellationScheduled = subscription.cancelAtPeriodEnd;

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
                        subscription.planName ?? 'اشتراك',
                        style: AppTypography.titleMedium,
                      ),
                    ),
                    BillingStatusBadge(
                      status: subscription.status,
                      serverLabel: subscription.statusLabel,
                      compact: true,
                    ),
                  ],
                ),
                AppSpacing.vXxs,
                Text(
                  'اشتراك #${subscription.billingSubscriptionId}',
                  textDirection: TextDirection.ltr,
                  style: AppTypography.caption.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                AppSpacing.vMd,
                Wrap(
                  spacing: AppSpacing.xxl,
                  runSpacing: AppSpacing.md,
                  children: [
                    if (subscription.currentPeriodStart != null)
                      _PeriodValue(
                        label: 'بداية الفترة',
                        value: subscription.currentPeriodStart!,
                      ),
                    if (subscription.currentPeriodEnd != null)
                      _PeriodValue(
                        label: 'نهاية الفترة',
                        value: subscription.currentPeriodEnd!,
                      ),
                    if (subscription.trialEnd != null)
                      _PeriodValue(
                        label: 'نهاية التجربة',
                        value: subscription.trialEnd!,
                      ),
                    if ((subscription.gracePeriodEndsAt ?? '').isNotEmpty)
                      _PeriodValue(
                        label: 'نهاية مهلة السماح',
                        value: subscription.gracePeriodEndsAt!,
                      ),
                  ],
                ),
                if (cancellationScheduled) ...[
                  AppSpacing.vMd,
                  Text(
                    'الإلغاء مجدول عند نهاية الفترة الحالية.',
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const CustomDivider(extent: 1),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                CustomButton.text(
                  text: 'التفاصيل',
                  onPressed: onDetails,
                ),
                if (status.canCancelSubscription)
                  CustomButton.outline(
                    text: cancellationScheduled ? 'إنهاء الآن' : 'إلغاء',
                    foregroundColor: cancellationScheduled
                        ? colors.error
                        : colors.onSurface,
                    onPressed: onCancel,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodValue extends StatelessWidget {
  const _PeriodValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 140,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.of(context).onSurfaceVariant,
          ),
        ),
        AppSpacing.vXxs,
        Text(
          value,
          textDirection: TextDirection.ltr,
          style: AppTypography.bodySmall,
        ),
      ],
    ),
  );
}
