import 'package:netsales/features/billing/domain/entities/billing_entitlement_feature_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_trial_policy_entity.dart';

class BillingEntitlementsEntity {
  const BillingEntitlementsEntity({
    this.subscription,
    this.trial,
    this.features = const [],
  });

  final BillingSubscriptionEntity? subscription;
  final BillingTrialPolicyEntity? trial;
  final List<BillingEntitlementFeatureEntity> features;
}
