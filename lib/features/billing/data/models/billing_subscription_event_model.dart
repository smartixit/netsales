import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_event_entity.dart';

class BillingSubscriptionEventModel extends BillingSubscriptionEventEntity {
  const BillingSubscriptionEventModel({
    required super.eventId,
    required super.eventType,
    super.fromStatus,
    super.toStatus,
    super.occurredAt,
  });

  factory BillingSubscriptionEventModel.fromJson(Map<String, dynamic> json) =>
      BillingSubscriptionEventModel(
        eventId: BillingModelValues.integer(json['event_id']),
        eventType: BillingModelValues.requiredString(json['event_type']),
        fromStatus: BillingModelValues.string(json['from_status']),
        toStatus: BillingModelValues.string(json['to_status']),
        occurredAt: BillingModelValues.string(json['occurred_at']),
      );
}
