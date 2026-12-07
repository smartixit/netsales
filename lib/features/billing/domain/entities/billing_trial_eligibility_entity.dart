import 'package:netsales/features/billing/domain/entities/billing_trial_policy_entity.dart';

class BillingTrialEligibilityEntity {
  const BillingTrialEligibilityEntity({
    required this.purchaseReady,
    required this.trialEligible,
    this.blockers = const [],
    this.reasonCode,
    this.trial,
  });

  final bool purchaseReady;
  final bool trialEligible;
  final List<String> blockers;
  final String? reasonCode;
  final BillingTrialPolicyEntity? trial;
}
