import 'package:netsales/features/billing/data/models/billing_currency_model.dart';
import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_entity.dart';

class BillingSubscriptionModel extends BillingSubscriptionEntity {
  const BillingSubscriptionModel({
    required super.billingSubscriptionId,
    required super.billingAccountId,
    required super.planId,
    required super.priceId,
    required super.status,
    super.statusLabel,
    super.planName,
    super.planKey,
    super.currency,
    super.quantity,
    super.currentPeriodStart,
    super.currentPeriodEnd,
    super.trialStart,
    super.trialEnd,
    super.serverNow,
    super.cancelAtPeriodEnd,
    super.gracePeriodEndsAt,
    super.createdAt,
  });

  factory BillingSubscriptionModel.fromJson(Map<String, dynamic> json) {
    final plan = BillingModelValues.map(json['plan']);
    final currencyJson = BillingModelValues.map(json['currency']);
    return BillingSubscriptionModel(
      billingSubscriptionId: BillingModelValues.integer(
        json['billing_subscription_id'],
      ),
      billingAccountId: BillingModelValues.integer(json['billing_account_id']),
      planId: BillingModelValues.integer(json['plan_id']),
      priceId: BillingModelValues.integer(json['price_id']),
      status: BillingModelValues.requiredString(json['status']),
      statusLabel: BillingModelValues.string(json['status_label']),
      planName: BillingModelValues.string(plan['name']),
      planKey: BillingModelValues.string(plan['plan_key']),
      currency: currencyJson.isEmpty
          ? null
          : BillingCurrencyModel.fromJson(currencyJson),
      quantity: BillingModelValues.integer(json['quantity'], fallback: 1),
      currentPeriodStart: BillingModelValues.string(
        json['current_period_start'],
      ),
      currentPeriodEnd: BillingModelValues.string(json['current_period_end']),
      trialStart: BillingModelValues.string(json['trial_start']),
      trialEnd: BillingModelValues.string(json['trial_end']),
      serverNow: BillingModelValues.string(json['server_now']),
      cancelAtPeriodEnd: BillingModelValues.boolean(
        json['cancel_at_period_end'],
      ),
      gracePeriodEndsAt: BillingModelValues.string(
        json['grace_period_ends_at'],
      ),
      createdAt: BillingModelValues.string(json['created_at']),
    );
  }
}
