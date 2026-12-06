import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';

class BillingPlanPriceEntity {
  const BillingPlanPriceEntity({
    required this.priceId,
    required this.currency,
    required this.unitAmountMinor,
    required this.unitAmount,
    required this.billingInterval,
    required this.billingIntervalLabel,
    this.setupFeeMinor = 0,
    this.setupFee,
    this.intervalCount = 1,
    this.isActive = true,
  });

  final int priceId;
  final BillingCurrencyEntity currency;
  final int unitAmountMinor;
  final String unitAmount;
  final String billingInterval;
  final String billingIntervalLabel;
  final int setupFeeMinor;
  final String? setupFee;
  final int intervalCount;
  final bool isActive;
}
