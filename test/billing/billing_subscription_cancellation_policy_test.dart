import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/enums/billing_status.dart';
import 'package:netsales/features/billing/domain/services/billing_subscription_cancellation_policy.dart';

void main() {
  group('BillingSubscriptionCancellationPolicy', () {
    test('allows period-end cancellation only while the service period is future', () {
      expect(
        BillingSubscriptionCancellationPolicy.canScheduleAtPeriodEnd(
          status: BillingStatus.active,
          currentPeriodEnd: '2026-12-06 16:00:00',
          serverNow: '2026-12-06T15:00:00+03:00',
        ),
        isTrue,
      );

      expect(
        BillingSubscriptionCancellationPolicy.canScheduleAtPeriodEnd(
          status: BillingStatus.trialing,
          currentPeriodEnd: '2026-12-06 14:59:59',
          serverNow: '2026-12-06T15:00:00+03:00',
        ),
        isFalse,
      );
    });

    test('uses the server offset for a timezone-less period end', () {
      expect(
        BillingSubscriptionCancellationPolicy.canScheduleAtPeriodEnd(
          status: BillingStatus.active,
          currentPeriodEnd: '2026-12-06 16:00:00',
          serverNow: '2026-12-06T15:00:00+03:00',
        ),
        isTrue,
      );
      expect(
        BillingSubscriptionCancellationPolicy.canScheduleAtPeriodEnd(
          status: BillingStatus.active,
          currentPeriodEnd: '2026-12-06 16:00:00',
          serverNow: '2026-12-06T13:00:00Z',
        ),
        isTrue,
      );
    });

    test('does not offer scheduling when backend timing data is missing', () {
      expect(
        BillingSubscriptionCancellationPolicy.canScheduleAtPeriodEnd(
          status: BillingStatus.active,
          currentPeriodEnd: '2026-12-06 16:00:00',
          serverNow: null,
        ),
        isFalse,
      );
      expect(
        BillingSubscriptionCancellationPolicy.canScheduleAtPeriodEnd(
          status: BillingStatus.active,
          currentPeriodEnd: null,
          serverNow: '2026-12-06T15:00:00+03:00',
        ),
        isFalse,
      );
    });

    test('never permits period-end scheduling for other states', () {
      expect(
        BillingSubscriptionCancellationPolicy.canScheduleAtPeriodEnd(
          status: BillingStatus.incomplete,
          currentPeriodEnd: '2026-12-06 16:00:00',
          serverNow: '2026-12-06T15:00:00+03:00',
        ),
        isFalse,
      );
    });
  });
}
