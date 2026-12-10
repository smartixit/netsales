import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_entity.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class BillingOverviewSubscriptionCard extends StatelessWidget {
  const BillingOverviewSubscriptionCard({
    required this.subscription,
    required this.onOpenSubscription,
    super.key,
  });

  final BillingSubscriptionEntity? subscription;
  final VoidCallback onOpenSubscription;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final planName = subscription?.planName ?? 'اشتراك NetSales';
    final planKey = subscription?.planKey;
    final periodStart = subscription?.currentPeriodStart;
    final periodEnd = subscription?.currentPeriodEnd;
    final subscriptionNumber =
        subscription?.billingSubscriptionId.toString();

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
                          status: subscription!.status,
                          serverLabel: subscription!.statusLabel,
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
                        _SubscriptionValue(
                          label: 'بداية الفترة الحالية',
                          value: periodStart,
                        ),
                        _SubscriptionValue(
                          label: 'نهاية الفترة الحالية',
                          value: periodEnd,
                        ),
                        if (subscriptionNumber != null)
                          _SubscriptionValue(
                            label: 'رقم الاشتراك',
                            value: subscriptionNumber,
                          ),
                      ],
                    ),
                  if (subscription?.trialEnd != null ||
                      subscription?.gracePeriodEndsAt != null ||
                      subscription?.cancelAtPeriodEnd == true) ...[
                    AppSpacing.vMd,
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (subscription?.trialEnd != null)
                          _LifecycleLabel(
                            text: 'نهاية التجربة: ${subscription!.trialEnd}',
                          ),
                        if (subscription?.gracePeriodEndsAt != null)
                          _LifecycleLabel(
                            text:
                                'نهاية مهلة السماح: ${subscription!.gracePeriodEndsAt}',
                          ),
                        if (subscription?.cancelAtPeriodEnd == true)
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

class _SubscriptionValue extends StatelessWidget {
  const _SubscriptionValue({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 132,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: Colors.white.withValues(alpha: 0.62),
            ),
          ),
          AppSpacing.vXxs,
          Text(
            value?.isNotEmpty == true ? value! : '—',
            textDirection: TextDirection.ltr,
            style: AppTypography.bodySmall.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LifecycleLabel extends StatelessWidget {
  const _LifecycleLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTypography.caption.copyWith(
      color: Colors.white.withValues(alpha: 0.82),
    ),
  );
}
