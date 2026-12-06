import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/data/models/billing_trial_policy_model.dart';
import 'package:netsales/features/billing/domain/entities/billing_trial_eligibility_entity.dart';

class BillingTrialEligibilityModel extends BillingTrialEligibilityEntity {
  const BillingTrialEligibilityModel({
    required super.purchaseReady,
    required super.trialEligible,
    super.blockers,
    super.reasonCode,
    super.trial,
  });

  factory BillingTrialEligibilityModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final trial = BillingModelValues.map(json['trial']);
    final policy = BillingModelValues.map(trial['policy']);
    return BillingTrialEligibilityModel(
      purchaseReady: BillingModelValues.boolean(json['purchase_ready']),
      trialEligible: BillingModelValues.boolean(trial['eligible']),
      blockers: (json['purchase_blockers'] is List
              ? json['purchase_blockers'] as List
              : const [])
          .map((value) => value.toString())
          .toList(growable: false),
      reasonCode: BillingModelValues.string(trial['reason_code']),
      trial: policy.isEmpty ? null : BillingTrialPolicyModel.fromJson(policy),
    );
  }
}
