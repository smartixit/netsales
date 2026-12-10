import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';

class BillingSubscriptionEntity {
  const BillingSubscriptionEntity({
    required this.billingSubscriptionId,
    required this.billingAccountId,
    required this.planId,
    required this.priceId,
    required this.status,
    this.statusLabel,
    this.planName,
    this.planKey,
    this.currency,
    this.quantity = 1,
    this.currentPeriodStart,
    this.currentPeriodEnd,
    this.trialStart,
    this.trialEnd,
    this.serverNow,
    this.cancelAtPeriodEnd = false,
    this.gracePeriodEndsAt,
    this.createdAt,
  });

  final int billingSubscriptionId;
  final int billingAccountId;
  final int planId;
  final int priceId;
  final String status;
  final String? statusLabel;
  final String? planName;
  final String? planKey;
  final BillingCurrencyEntity? currency;
  final int quantity;
  final String? currentPeriodStart;
  final String? currentPeriodEnd;
  final String? trialStart;
  final String? trialEnd;
  final String? serverNow;
  final bool cancelAtPeriodEnd;
  final String? gracePeriodEndsAt;
  final String? createdAt;
}
