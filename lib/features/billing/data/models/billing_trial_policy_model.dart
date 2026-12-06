import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_trial_policy_entity.dart';

class BillingTrialAdjustmentModel extends BillingTrialAdjustmentEntity {
  const BillingTrialAdjustmentModel({
    required super.adjustmentType,
    super.previousTrialEnd,
    super.newTrialEnd,
    super.reason,
    super.occurredAt,
  });

  factory BillingTrialAdjustmentModel.fromJson(Map<String, dynamic> json) =>
      BillingTrialAdjustmentModel(
        adjustmentType: BillingModelValues.requiredString(
          json['adjustment_type'],
        ),
        previousTrialEnd: BillingModelValues.string(
          json['previous_trial_end'],
        ),
        newTrialEnd: BillingModelValues.string(json['new_trial_end']),
        reason: BillingModelValues.string(json['reason']),
        occurredAt: BillingModelValues.string(json['occurred_at']),
      );
}

class BillingTrialPolicyModel extends BillingTrialPolicyEntity {
  const BillingTrialPolicyModel({
    super.status,
    super.durationValue,
    super.durationUnit,
    super.startTrigger,
    super.redemptionScope,
    super.eligibilityMode,
    super.requiresManualApproval,
    super.endBehavior,
    super.entitlementMode,
    super.allowedFeatures,
    super.start,
    super.end,
    super.startAt,
    super.endAt,
    super.serverNow,
    super.awaitingFirstActivation,
    super.adjustments,
  });

  factory BillingTrialPolicyModel.fromJson(Map<String, dynamic> json) =>
      BillingTrialPolicyModel(
        status: BillingModelValues.string(json['status']),
        durationValue: json['duration_value'] == null
            ? null
            : BillingModelValues.integer(json['duration_value']),
        durationUnit: BillingModelValues.string(json['duration_unit']),
        startTrigger: BillingModelValues.string(json['start_trigger']),
        redemptionScope: BillingModelValues.string(json['redemption_scope']),
        eligibilityMode: BillingModelValues.string(json['eligibility_mode']),
        requiresManualApproval: BillingModelValues.boolean(
          json['requires_manual_approval'],
        ),
        endBehavior: BillingModelValues.string(json['end_behavior']),
        entitlementMode: BillingModelValues.string(
          json['entitlement_mode'],
        ),
        allowedFeatures: (json['allowed_features'] is List
                ? json['allowed_features'] as List
                : const [])
            .map((value) => value.toString())
            .toList(growable: false),
        start: BillingModelValues.string(json['start']),
        end: BillingModelValues.string(json['end']),
        startAt: BillingModelValues.string(json['start_at'] ?? json['start']),
        endAt: BillingModelValues.string(json['end_at'] ?? json['end']),
        serverNow: BillingModelValues.string(json['server_now']),
        awaitingFirstActivation: BillingModelValues.boolean(
          json['awaiting_first_activation'],
        ),
        adjustments: BillingModelValues.maps(json['adjustments'])
            .map(BillingTrialAdjustmentModel.fromJson)
            .toList(growable: false),
      );
}
