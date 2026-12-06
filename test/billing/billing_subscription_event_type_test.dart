import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/enums/billing_subscription_event_type.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';

void main() {
  group('BillingSubscriptionEventType', () {
    test('maps exact lifecycle wire identifiers through the central registry', () {
      final trialStarted = EnumPresentationRegistry.resolveBillingSubscriptionEventType(
        BillingSubscriptionEventType.fromWire('TRIAL_STARTED'),
      );
      final paymentRecovered = EnumPresentationRegistry.resolveBillingSubscriptionEventType(
        BillingSubscriptionEventType.fromWire('PAYMENT_RECOVERED'),
      );
      final canceledAtPeriodEnd = EnumPresentationRegistry.resolveBillingSubscriptionEventType(
        BillingSubscriptionEventType.fromWire('SUBSCRIPTION_CANCELED_AT_PERIOD_END'),
      );

      expect(trialStarted.label, 'بدأت الفترة التجريبية');
      expect(paymentRecovered.label, 'استُعيد الاشتراك بعد السداد');
      expect(canceledAtPeriodEnd.label, 'انتهى الاشتراك عند نهاية الفترة');
      expect(trialStarted.isKnown, isTrue);
    });

    test('preserves case-sensitive wire identity and neutral unknown fallback', () {
      expect(
        BillingSubscriptionEventType.fromWire('trial_started'),
        BillingSubscriptionEventType.unknown,
      );
      final unknown = EnumPresentationRegistry.resolveBillingSubscriptionEventType(
        BillingSubscriptionEventType.fromWire('NEW_EVENT_TYPE'),
        rawValue: 'NEW_EVENT_TYPE',
      );
      final empty = EnumPresentationRegistry.resolveBillingSubscriptionEventType(
        BillingSubscriptionEventType.unknown,
      );

      expect(unknown.label, 'NEW EVENT TYPE');
      expect(unknown.isKnown, isFalse);
      expect(empty.label, 'حدث في دورة الاشتراك');
      expect(empty.isKnown, isFalse);
    });

    test('server localized label takes precedence over registry fallback', () {
      final presentation = EnumPresentationRegistry.resolveBillingSubscriptionEventType(
        BillingSubscriptionEventType.trialStarted,
        serverLabel: 'بدأت التجربة',
      );

      expect(presentation.label, 'بدأت التجربة');
    });
  });
}
