import 'package:netsales/core/enums/billing_subscription_event_type.dart';

class BillingSubscriptionEventEntity {
  const BillingSubscriptionEventEntity({
    required this.eventId,
    required this.eventType,
    this.eventTypeLabel,
    this.fromStatus,
    this.toStatus,
    this.occurredAt,
  });

  final int eventId;
  final String eventType;
  final String? eventTypeLabel;
  final String? fromStatus;
  final String? toStatus;
  final String? occurredAt;

  BillingSubscriptionEventType get typedEventType =>
      BillingSubscriptionEventType.fromWire(eventType);
}
