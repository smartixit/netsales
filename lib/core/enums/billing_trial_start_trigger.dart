enum BillingTrialStartTrigger {
  purchase('PURCHASE'),
  firstActivation('FIRST_ACTIVATION'),
  unknown('');

  const BillingTrialStartTrigger(this.wireValue);

  final String wireValue;

  static BillingTrialStartTrigger fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return BillingTrialStartTrigger.unknown;
    return values.firstWhere(
      (trigger) => trigger.wireValue == value,
      orElse: () => BillingTrialStartTrigger.unknown,
    );
  }
}
