import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class BillingOverviewSubscriptionCard extends StatelessWidget {
  const BillingOverviewSubscriptionCard({
    required this.subscription,
    required this.onOpenSubscription,
    super.key,
  });

  final Map<String, dynamic>? subscription;
  final VoidCallback onOpenSubscription;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final rawPlan = subscription?['plan'];
    final plan = rawPlan is Map
        ? Map<String, dynamic>.from(rawPlan)
        : const <String, dynamic>{};
    final planName = plan['name']?.toString() ?? 'اشتراك NetSales';
    final planKey = plan['plan_key']?.toString();
    final periodStart = subscription?['current_period_start']?.toString();
    final periodEnd = subscription?['current_period_end']?.toString();
    final subscriptionNumber =
        subscription?['billing_subscription_id']?.toString();

    return CustomSurfaceCard(
      padding: EdgeInsets.zero,
      backgroundColor: colors.emeraldDeep,
      borderColor: colors.emeraldDeep,
      borderWidth: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: colors.executiveHeroGradient,
          borderRadius: AppRadius.lgRadius,
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              top: -74,
              start: -58,
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                    width: 1,
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              bottom: -104,
              start: 88,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                    width: 1,
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'اشتراك الشبكة الحالي',
                          style: AppTypography.bodySmall.copyWith(
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                      ),
                      if (subscription != null)
                        BillingStatusBadge(
                          status: subscription?['status']?.toString(),
                          serverLabel:
                              subscription?['status_label']?.toString(),
                          compact: true,
                        )
                      else
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: AppRadius.fullRadius,
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            child: Text(
                              'بدون اشتراك',
                              style: AppTypography.labelSmall.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  AppSpacing.vMd,
                  Text(
                    subscription == null ? 'ابدأ باختيار خطة' : planName,
                    style: AppTypography.headlineSmall.copyWith(
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (planKey != null && planKey.isNotEmpty) ...[
                    AppSpacing.vXxs,
                    Text(
                      planKey.toUpperCase(),
                      textDirection: TextDirection.ltr,
                      style: AppTypography.labelSmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.58),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                  AppSpacing.vLg,
                  Divider(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.17),
                  ),
                  AppSpacing.vMd,
                  if (subscription == null)
                    Text(
                      'لا توجد دورة اشتراك نشطة مرتبطة بحساب الفوترة هذا.',
                      style: AppTypography.bodySmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.78),
                      ),
                    )
                  else
                    Wrap(
                      spacing: AppSpacing.xxl,
                      runSpacing: AppSpacing.md,
                      children: [
                        SizedBox(
                          width: 132,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'بداية الفترة الحالية',
                                style: AppTypography.labelSmall.copyWith(
                                  color: Colors.white.withValues(alpha: 0.62),
                                ),
                              ),
                              AppSpacing.vXxs,
                              Text(
                                periodStart?.isNotEmpty == true
                                    ? periodStart!
                                    : '—',
                                textDirection: TextDirection.ltr,
                                style: AppTypography.bodySmall.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 132,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'نهاية الفترة الحالية',
                                style: AppTypography.labelSmall.copyWith(
                                  color: Colors.white.withValues(alpha: 0.62),
                                ),
                              ),
                              AppSpacing.vXxs,
                              Text(
                                periodEnd?.isNotEmpty == true ? periodEnd! : '—',
                                textDirection: TextDirection.ltr,
                                style: AppTypography.bodySmall.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (subscriptionNumber != null)
                          SizedBox(
                            width: 132,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'رقم الاشتراك',
                                  style: AppTypography.labelSmall.copyWith(
                                    color: Colors.white.withValues(alpha: 0.62),
                                  ),
                                ),
                                AppSpacing.vXxs,
                                Text(
                                  subscriptionNumber,
                                  textDirection: TextDirection.ltr,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  if (subscription?['trial_end'] != null ||
                      subscription?['grace_period_ends_at'] != null ||
                      subscription?['cancel_at_period_end'] == true) ...[
                    AppSpacing.vMd,
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (subscription?['trial_end'] != null)
                          Text(
                            'نهاية التجربة: \${subscription?['trial_end']}',
                            style: AppTypography.caption.copyWith(
                              color: Colors.white.withValues(alpha: 0.82),
                            ),
                          ),
                        if (subscription?['grace_period_ends_at'] != null)
                          Text(
                            'نهاية مهلة السماح: \${subscription?['grace_period_ends_at']}',
                            style: AppTypography.caption.copyWith(
                              color: Colors.white.withValues(alpha: 0.82),
                            ),
                          ),
                        if (subscription?['cancel_at_period_end'] == true)
                          Text(
                            'الإلغاء مجدول عند نهاية الفترة الحالية',
                            style: AppTypography.caption.copyWith(
                              color: colors.executiveGoldAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ],
                  AppSpacing.vLg,
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: CustomButton.outline(
                      text: subscription == null
                          ? 'استعراض الخطط'
                          : 'إدارة الاشتراك',
                      suffix: Icons.arrow_forward_rounded,
                      foregroundColor: Colors.white,
                      borderColor: Colors.white.withValues(alpha: 0.34),
                      onPressed: onOpenSubscription,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
