import 'package:netsales/core/enums/billing_status.dart';
import 'package:netsales/core/enums/billing_trial_adjustment_type.dart';
import 'package:netsales/core/enums/billing_trial_duration_unit.dart';
import 'package:netsales/core/enums/billing_trial_eligibility_mode.dart';
import 'package:netsales/core/enums/billing_trial_end_behavior.dart';
import 'package:netsales/core/enums/billing_trial_entitlement_mode.dart';
import 'package:netsales/core/enums/billing_trial_redemption_scope.dart';
import 'package:netsales/core/enums/billing_trial_start_trigger.dart';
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
        adjustmentType: BillingTrialAdjustmentType.fromWire(
          BillingModelValues.string(json['adjustment_type']),
        ),
        previousTrialEnd: BillingModelValues.dateTime(
          json['previous_trial_end'],
        ),
        newTrialEnd: BillingModelValues.dateTime(json['new_trial_end']),
        reason: BillingModelValues.string(json['reason']),
        occurredAt: BillingModelValues.dateTime(json['occurred_at']),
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
        status: json['status'] == null
            ? null
            : BillingStatus.fromWire(
                BillingModelValues.requiredString(json['status']),
              ),
        durationValue: json['duration_value'] == null
            ? null
            : BillingModelValues.integer(json['duration_value']),
        durationUnit: BillingTrialDurationUnit.fromWire(
          BillingModelValues.string(json['duration_unit']),
        ),
        startTrigger: BillingTrialStartTrigger.fromWire(
          BillingModelValues.string(json['start_trigger']),
        ),
        redemptionScope: BillingTrialRedemptionScope.fromWire(
          BillingModelValues.string(json['redemption_scope']),
        ),
        eligibilityMode: BillingTrialEligibilityMode.fromWire(
          BillingModelValues.string(json['eligibility_mode']),
        ),
        requiresManualApproval: BillingModelValues.boolean(
          json['requires_manual_approval'],
        ),
        endBehavior: BillingTrialEndBehavior.fromWire(
          BillingModelValues.string(json['end_behavior']),
        ),
        entitlementMode: BillingTrialEntitlementMode.fromWire(
          BillingModelValues.string(json['entitlement_mode']),
        ),
        allowedFeatures: BillingModelValues.strings(
          json['allowed_features'] ??
              BillingModelValues.map(json['entitlement_config'])[
                  'allowed_features'],
        ),
        start: BillingModelValues.dateTime(json['start']),
        end: BillingModelValues.dateTime(json['end']),
        startAt: BillingModelValues.dateTime(
          json['start_at'] ?? json['start'],
        ),
        endAt: BillingModelValues.dateTime(json['end_at'] ?? json['end']),
        serverNow: BillingModelValues.dateTime(json['server_now']),
        awaitingFirstActivation: BillingModelValues.boolean(
          json['awaiting_first_activation'],
        ),
        adjustments: BillingModelValues.maps(json['adjustments'])
            .map(BillingTrialAdjustmentModel.fromJson)
            .toList(growable: false),
      );
}
