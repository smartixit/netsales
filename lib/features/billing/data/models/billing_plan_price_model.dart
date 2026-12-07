import 'package:netsales/features/billing/data/models/billing_currency_model.dart';
import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_price_entity.dart';

class BillingPlanPriceModel extends BillingPlanPriceEntity {
  const BillingPlanPriceModel({
    required super.priceId,
    required super.currency,
    required super.unitAmountMinor,
    required super.unitAmount,
    required super.billingInterval,
    required super.billingIntervalLabel,
    super.setupFeeMinor,
    super.setupFee,
    super.intervalCount,
    super.isActive,
  });

  factory BillingPlanPriceModel.fromJson(Map<String, dynamic> json) =>
      BillingPlanPriceModel(
        priceId: BillingModelValues.integer(json['price_id']),
        currency: BillingCurrencyModel.fromJson(
          BillingModelValues.map(json['currency']),
        ),
        unitAmountMinor: BillingModelValues.integer(
          json['unit_amount_minor'],
        ),
        unitAmount: BillingModelValues.requiredString(
          json['unit_amount'],
          fallback: '0',
        ),
        billingInterval: BillingModelValues.requiredString(
          json['billing_interval'],
        ),
        billingIntervalLabel: BillingModelValues.requiredString(
          json['billing_interval_label'],
        ),
        setupFeeMinor: BillingModelValues.integer(json['setup_fee_minor']),
        setupFee: BillingModelValues.string(json['setup_fee']),
        intervalCount: BillingModelValues.integer(
          json['interval_count'],
          fallback: 1,
        ),
        isActive: BillingModelValues.boolean(json['is_active'], fallback: true),
      );
}
