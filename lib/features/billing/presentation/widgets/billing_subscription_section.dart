import 'package:flutter/material.dart';
import 'package:netsales/core/enums/billing_status.dart';
import 'package:netsales/features/billing/domain/services/billing_subscription_cancellation_policy.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_collection_status_options.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_cursor_collection_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_dialogs.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_info_list_tile.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/dividers/custom_divider.dart';

class BillingSubscriptionSection extends StatelessWidget {
  const BillingSubscriptionSection({required this.controller, super.key});

  final BillingController controller;

  @override
  Widget build(BuildContext context) {
    return BillingCursorCollectionSection(
      title: 'الاشتراك الحالي',
      emptyTitle: 'لا يوجد اشتراك مسجل حالياً',
      page: controller.subscriptionsPage,
      itemBuilder: _tile,
      onLoadMore: controller.loadMoreSubscriptions,
      loadMoreLabel: 'تحميل المزيد من الاشتراكات',
      filterState: controller.subscriptionsFilter,
      statusOptions: BillingCollectionStatusOptions.build(
        controller.subscriptionsFilter.statusValues,
      ),
      onSearchChanged: controller.searchSubscriptions,
      onStatusChanged: controller.setSubscriptionStatus,
      onRefresh: controller.refreshSubscriptions,
      searchHint: 'ابحث باسم الخطة أو رقم الاشتراك',
    );
  }

  Widget _tile(Map<String, dynamic> subscription) {
    final id = (subscription['billing_subscription_id'] as num?)?.toInt();
    final status = BillingStatus.fromWire(subscription['status']?.toString());
    final cancellationScheduled = subscription['cancel_at_period_end'] == true;
    final canSchedulePeriodEnd =
        BillingSubscriptionCancellationPolicy.canScheduleAtPeriodEnd(
          status: status,
          currentPeriodEnd:
              subscription['current_period_end']?.toString(),
          serverNow: subscription['server_now']?.toString(),
        );
    final gracePeriodEnd = subscription['grace_period_ends_at']?.toString();
    final trialEnd = subscription['trial_end']?.toString();
    final rawPlan = subscription['plan'];
    final plan = rawPlan is Map
        ? Map<String, dynamic>.from(rawPlan)
        : const <String, dynamic>{};

    return CustomSurfaceCard(
      margin: const EdgeInsets.all(4),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomInfoListTile(
            title: Text(plan['name']?.toString() ?? 'اشتراك'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BillingStatusBadge(
                  status: subscription['status']?.toString(),
                  serverLabel: subscription['status_label']?.toString(),
                ),
                Text(
                  'نهاية الفترة: ${subscription['current_period_end']?.toString() ?? '—'}',
                ),
                if (status == BillingStatus.trialing && trialEnd != null)
                  Text('نهاية التجربة: $trialEnd'),
                if (gracePeriodEnd != null && gracePeriodEnd.isNotEmpty)
                  Text('نهاية مهلة السماح: $gracePeriodEnd'),
                if (cancellationScheduled)
                  const Text('الإلغاء مجدول عند نهاية الفترة الحالية.'),
              ],
            ),
          ),
          const CustomDivider(extent: 1),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 14, 8),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 6,
              runSpacing: 4,
              children: [
                CustomButton.text(
                  text: 'التفاصيل',
                  onPressed: id == null
                      ? null
                      : () => BillingDialogs.subscriptionDetails(controller, id),
                ),
                if (status.canCancelSubscription)
                  CustomButton.outline(
                    text: cancellationScheduled ? 'إنهاء الآن' : 'إلغاء',
                    onPressed: id == null
                        ? null
                        : () => BillingDialogs.cancelSubscription(
                            controller,
                            id,
                            allowPeriodEnd:
                                canSchedulePeriodEnd && !cancellationScheduled,
                            alreadyScheduled: cancellationScheduled,
                          ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
