import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/enums/billing_status.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/services/billing_subscription_cancellation_policy.dart';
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

  final Map<String, dynamic> subscription;
  final VoidCallback? onDetails;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final status = BillingStatus.fromWire(subscription['status']?.toString());
    final cancellationScheduled =
        subscription['cancel_at_period_end'] == true;
    final canSchedulePeriodEnd =
        BillingSubscriptionCancellationPolicy.canScheduleAtPeriodEnd(
          status: status,
          currentPeriodEnd: subscription['current_period_end']?.toString(),
          serverNow: subscription['server_now']?.toString(),
        );
    final rawPlan = subscription['plan'];
    final plan = rawPlan is Map
        ? Map<String, dynamic>.from(rawPlan)
        : const <String, dynamic>{};
    final planName = plan['name']?.toString() ?? 'اشتراك';
    final subscriptionId =
        subscription['billing_subscription_id']?.toString();
    final periodStart = subscription['current_period_start']?.toString();
    final periodEnd = subscription['current_period_end']?.toString();
    final trialEnd = subscription['trial_end']?.toString();
    final gracePeriodEnd =
        subscription['grace_period_ends_at']?.toString();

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
                        planName,
                        style: AppTypography.titleMedium,
                      ),
                    ),
                    BillingStatusBadge(
                      status: subscription['status']?.toString(),
                      serverLabel: subscription['status_label']?.toString(),
                      compact: true,
                    ),
                  ],
                ),
                if (subscriptionId != null) ...[
                  AppSpacing.vXxs,
                  Text(
                    'اشتراك #$subscriptionId',
                    textDirection: TextDirection.ltr,
                    style: AppTypography.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
                AppSpacing.vMd,
                Wrap(
                  spacing: AppSpacing.xxl,
                  runSpacing: AppSpacing.md,
                  children: [
                    if (periodStart != null)
                      SizedBox(
                        width: 140,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'بداية الفترة',
                              style: AppTypography.labelSmall.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            AppSpacing.vXxs,
                            Text(
                              periodStart,
                              textDirection: TextDirection.ltr,
                              style: AppTypography.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    if (periodEnd != null)
                      SizedBox(
                        width: 140,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'نهاية الفترة',
                              style: AppTypography.labelSmall.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            AppSpacing.vXxs,
                            Text(
                              periodEnd,
                              textDirection: TextDirection.ltr,
                              style: AppTypography.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    if (trialEnd != null)
                      SizedBox(
                        width: 140,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'نهاية التجربة',
                              style: AppTypography.labelSmall.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            AppSpacing.vXxs,
                            Text(
                              trialEnd,
                              textDirection: TextDirection.ltr,
                              style: AppTypography.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    if (gracePeriodEnd != null &&
                        gracePeriodEnd.isNotEmpty)
                      SizedBox(
                        width: 140,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'نهاية مهلة السماح',
                              style: AppTypography.labelSmall.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            AppSpacing.vXxs,
                            Text(
                              gracePeriodEnd,
                              textDirection: TextDirection.ltr,
                              style: AppTypography.bodySmall,
                            ),
                          ],
                        ),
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
