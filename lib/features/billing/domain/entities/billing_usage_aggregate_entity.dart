import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';

class BillingUsageAggregateEntity {
  const BillingUsageAggregateEntity({
    required this.usageAggregateId,
    required this.meterKey,
    required this.meterName,
    required this.periodStart,
    required this.periodEnd,
    required this.quantity,
    this.unit,
    this.aggregation,
    this.resetPeriod,
    this.amountMinor = 0,
    this.currency,
    this.lastEventAt,
  });

  final int usageAggregateId;
  final String meterKey;
  final String meterName;
  final String periodStart;
  final String periodEnd;
  final String quantity;
  final String? unit;
  final String? aggregation;
  final String? resetPeriod;
  final int amountMinor;
  final BillingCurrencyEntity? currency;
  final String? lastEventAt;
}
