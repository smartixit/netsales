import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_resource_quota_entity.dart';

class BillingResourceQuotaModel extends BillingResourceQuotaEntity {
  const BillingResourceQuotaModel({
    required super.used,
    required super.unlimited,
    required super.exhausted,
    super.limit,
    super.remaining,
    super.utilizationPercent,
  });

  factory BillingResourceQuotaModel.fromJson(Map<String, dynamic> json) =>
      BillingResourceQuotaModel(
        used: BillingModelValues.integer(json['used']),
        unlimited: BillingModelValues.boolean(json['unlimited']),
        exhausted: BillingModelValues.boolean(json['exhausted']),
        limit: json['limit'] == null
            ? null
            : BillingModelValues.integer(json['limit']),
        remaining: json['remaining'] == null
            ? null
            : BillingModelValues.integer(json['remaining']),
        utilizationPercent: BillingModelValues.decimal(
          json['utilization_percent'],
        ),
      );
}
