import 'package:flutter/material.dart';
import 'package:netsales/core/enums/billing_status.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_entity.dart';
import 'package:netsales/features/billing/domain/services/billing_subscription_cancellation_policy.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_collection_status_options.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_cursor_collection_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_dialogs.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_subscription_history_card.dart';

class BillingSubscriptionSection extends StatelessWidget {
  const BillingSubscriptionSection({required this.controller, super.key});

  final BillingController controller;

  @override
  Widget build(BuildContext context) {
    return BillingCursorCollectionSection(
      title: 'دورة الاشتراك',
      emptyTitle: 'لا يوجد اشتراك مسجل حالياً',
      page: controller.subscriptionsPage,
      itemBuilder: (subscription) {
        final BillingSubscriptionEntity typedSubscription = subscription;
        final id = typedSubscription.billingSubscriptionId;
        final status = BillingStatus.fromWire(typedSubscription.status);
        final cancellationScheduled = typedSubscription.cancelAtPeriodEnd;
        final canSchedulePeriodEnd =
            BillingSubscriptionCancellationPolicy.canScheduleAtPeriodEnd(
              status: status,
              currentPeriodEnd: typedSubscription.currentPeriodEnd,
              serverNow: typedSubscription.serverNow,
            );

        return BillingSubscriptionHistoryCard(
          subscription: typedSubscription,
          onDetails: id == null
              ? null
              : () => BillingDialogs.subscriptionDetails(controller, id),
          onCancel: id == null || !status.canCancelSubscription
              ? null
              : () => BillingDialogs.cancelSubscription(
                  controller,
                  id,
                  allowPeriodEnd:
                      canSchedulePeriodEnd && !cancellationScheduled,
                  alreadyScheduled: cancellationScheduled,
                ),
        );
      },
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
}
