class BillingSubscriptionEventEntity {
  const BillingSubscriptionEventEntity({
    required this.eventId,
    required this.eventType,
    this.fromStatus,
    this.toStatus,
    this.occurredAt,
  });

  final int eventId;
  final String eventType;
  final String? fromStatus;
  final String? toStatus;
  final String? occurredAt;
}
