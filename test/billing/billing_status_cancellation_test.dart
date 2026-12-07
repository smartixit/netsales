import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/enums/billing_status.dart';

void main() {
  group('BillingStatus subscription cancellation capabilities', () {
    test('only active and trialing subscriptions can schedule cancellation', () {
      expect(
        BillingStatus.active.canScheduleSubscriptionCancellation,
        isTrue,
      );
      expect(
        BillingStatus.trialing.canScheduleSubscriptionCancellation,
        isTrue,
      );

      for (final status in [
        BillingStatus.incomplete,
        BillingStatus.pastDue,
        BillingStatus.paused,
        BillingStatus.suspended,
        BillingStatus.canceled,
        BillingStatus.expired,
        BillingStatus.unknown,
      ]) {
        expect(status.canScheduleSubscriptionCancellation, isFalse);
      }
    });

    test('only backend-cancelable subscription states expose cancellation', () {
      for (final status in [
        BillingStatus.incomplete,
        BillingStatus.trialing,
        BillingStatus.active,
        BillingStatus.pastDue,
        BillingStatus.paused,
      ]) {
        expect(status.canCancelSubscription, isTrue);
      }

      for (final status in [
        BillingStatus.suspended,
        BillingStatus.canceled,
        BillingStatus.ended,
        BillingStatus.expired,
        BillingStatus.unknown,
      ]) {
        expect(status.canCancelSubscription, isFalse);
      }
    });
  });
}
