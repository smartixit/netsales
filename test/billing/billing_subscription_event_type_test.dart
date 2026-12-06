import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/enums/billing_subscription_event_type.dart';

void main() {
  group('BillingSubscriptionEventType', () {
    test('maps lifecycle events to user-facing Arabic labels', () {
      expect(
        BillingSubscriptionEventType.displayLabel('TRIAL_STARTED'),
        'بدأت الفترة التجريبية',
      );
      expect(
        BillingSubscriptionEventType.displayLabel('PAYMENT_RECOVERED'),
        'استُعيد الاشتراك بعد السداد',
      );
      expect(
        BillingSubscriptionEventType.displayLabel(
          'SUBSCRIPTION_CANCELED_AT_PERIOD_END',
        ),
        'انتهى الاشتراك عند نهاية الفترة',
      );
    });

    test('preserves unknown server event identifiers in a readable fallback', () {
      expect(
        BillingSubscriptionEventType.displayLabel('NEW_EVENT_TYPE'),
        'NEW EVENT TYPE',
      );
      expect(
        BillingSubscriptionEventType.displayLabel(null),
        'حدث في دورة الاشتراك',
      );
    });
  });
}
