import 'package:netsales/core/enums/billing_status.dart';
import 'package:netsales/core/enums/billing_trial_adjustment_type.dart';
import 'package:netsales/core/enums/billing_trial_duration_unit.dart';
import 'package:netsales/core/enums/billing_trial_eligibility_mode.dart';
import 'package:netsales/core/enums/billing_trial_end_behavior.dart';
import 'package:netsales/core/enums/billing_trial_entitlement_mode.dart';
import 'package:netsales/core/enums/billing_trial_redemption_scope.dart';
import 'package:netsales/core/enums/billing_trial_start_trigger.dart';

class BillingTrialPolicyEntity {
  const BillingTrialPolicyEntity({
    this.status,
    this.durationValue,
    this.durationUnit = BillingTrialDurationUnit.unknown,
    this.startTrigger = BillingTrialStartTrigger.unknown,
    this.redemptionScope = BillingTrialRedemptionScope.unknown,
    this.eligibilityMode = BillingTrialEligibilityMode.unknown,
    this.requiresManualApproval = false,
    this.endBehavior = BillingTrialEndBehavior.unknown,
    this.entitlementMode = BillingTrialEntitlementMode.unknown,
    this.allowedFeatures = const [],
    this.start,
    this.end,
    this.startAt,
    this.endAt,
    this.serverNow,
    this.awaitingFirstActivation = false,
    this.adjustments = const [],
  });

  final BillingStatus? status;
  final int? durationValue;
  final BillingTrialDurationUnit durationUnit;
  final BillingTrialStartTrigger startTrigger;
  final BillingTrialRedemptionScope redemptionScope;
  final BillingTrialEligibilityMode eligibilityMode;
  final bool requiresManualApproval;
  final BillingTrialEndBehavior endBehavior;
  final BillingTrialEntitlementMode entitlementMode;
  final List<String> allowedFeatures;
  final DateTime? start;
  final DateTime? end;
  final DateTime? startAt;
  final DateTime? endAt;
  final DateTime? serverNow;
  final bool awaitingFirstActivation;
  final List<BillingTrialAdjustmentEntity> adjustments;
}

class BillingTrialAdjustmentEntity {
  const BillingTrialAdjustmentEntity({
    required this.adjustmentType,
    this.previousTrialEnd,
    this.newTrialEnd,
    this.reason,
    this.occurredAt,
  });

  final BillingTrialAdjustmentType adjustmentType;
  final DateTime? previousTrialEnd;
  final DateTime? newTrialEnd;
  final String? reason;
  final DateTime? occurredAt;
}
