import 'package:netsales/features/billing/data/models/billing_currency_model.dart';
import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_usage_aggregate_entity.dart';

class BillingUsageAggregateModel extends BillingUsageAggregateEntity {
  const BillingUsageAggregateModel({
    required super.usageAggregateId,
    required super.meterKey,
    required super.meterName,
    required super.periodStart,
    required super.periodEnd,
    required super.quantity,
    super.unit,
    super.aggregation,
    super.resetPeriod,
    super.amountMinor,
    super.currency,
    super.lastEventAt,
  });

  factory BillingUsageAggregateModel.fromJson(Map<String, dynamic> json) {
    final meter = BillingModelValues.map(json['meter']);
    final currency = BillingModelValues.map(json['currency']);
    return BillingUsageAggregateModel(
      usageAggregateId: BillingModelValues.integer(
        json['usage_aggregate_id'],
      ),
      meterKey: BillingModelValues.requiredString(
        meter['meter_key'] ?? json['meter_key'],
      ),
      meterName: BillingModelValues.requiredString(
        meter['name'] ?? json['meter_name'] ?? json['meter_key'],
      ),
      periodStart: BillingModelValues.requiredString(json['period_start']),
      periodEnd: BillingModelValues.requiredString(json['period_end']),
      quantity: BillingModelValues.requiredString(json['quantity']),
      unit: BillingModelValues.string(meter['unit'] ?? json['unit']),
      aggregation: BillingModelValues.string(
        meter['aggregation'] ?? json['aggregation'],
      ),
      resetPeriod: BillingModelValues.string(
        meter['reset_period'] ?? json['reset_period'],
      ),
      amountMinor: BillingModelValues.integer(json['amount_minor']),
      currency: currency.isEmpty
          ? null
          : BillingCurrencyModel.fromJson(currency),
      lastEventAt: BillingModelValues.string(json['last_event_at']),
    );
  }
}
