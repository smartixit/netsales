class BillingTrialPolicyEntity {
  const BillingTrialPolicyEntity({
    this.status,
    this.durationValue,
    this.durationUnit,
    this.startTrigger,
    this.redemptionScope,
    this.eligibilityMode,
    this.requiresManualApproval = false,
    this.endBehavior,
    this.entitlementMode,
    this.allowedFeatures = const [],
    this.start,
    this.end,
    this.startAt,
    this.endAt,
    this.serverNow,
    this.awaitingFirstActivation = false,
    this.adjustments = const [],
  });

  final String? status;
  final int? durationValue;
  final String? durationUnit;
  final String? startTrigger;
  final String? redemptionScope;
  final String? eligibilityMode;
  final bool requiresManualApproval;
  final String? endBehavior;
  final String? entitlementMode;
  final List<String> allowedFeatures;
  final String? start;
  final String? end;
  final String? startAt;
  final String? endAt;
  final String? serverNow;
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

  final String adjustmentType;
  final String? previousTrialEnd;
  final String? newTrialEnd;
  final String? reason;
  final String? occurredAt;
}
