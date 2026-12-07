import 'package:netsales/features/billing/data/models/billing_entitlement_feature_model.dart';
import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/data/models/billing_subscription_model.dart';
import 'package:netsales/features/billing/data/models/billing_trial_policy_model.dart';
import 'package:netsales/features/billing/domain/entities/billing_entitlements_entity.dart';

class BillingEntitlementsModel extends BillingEntitlementsEntity {
  const BillingEntitlementsModel({
    super.subscription,
    super.trial,
    super.features,
  });

  factory BillingEntitlementsModel.fromJson(Map<String, dynamic> json) {
    final subscriptionJson = BillingModelValues.map(json['subscription']);
    final trialJson = BillingModelValues.map(json['trial']);
    return BillingEntitlementsModel(
      subscription: subscriptionJson.isEmpty
          ? null
          : BillingSubscriptionModel.fromJson(subscriptionJson),
      trial: trialJson.isEmpty
          ? null
          : BillingTrialPolicyModel.fromJson(trialJson),
      features: BillingModelValues.maps(json['features'])
          .map(BillingEntitlementFeatureModel.fromJson)
          .toList(growable: false),
    );
  }
}
