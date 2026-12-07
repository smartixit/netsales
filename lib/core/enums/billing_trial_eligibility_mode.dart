enum BillingTrialEligibilityMode {
  all('ALL'),
  newNetwork('NEW_NETWORK'),
  newBillingAccount('NEW_BILLING_ACCOUNT'),
  unknown('');

  const BillingTrialEligibilityMode(this.wireValue);

  final String wireValue;

  static BillingTrialEligibilityMode fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return BillingTrialEligibilityMode.unknown;
    return values.firstWhere(
      (mode) => mode.wireValue == value,
      orElse: () => BillingTrialEligibilityMode.unknown,
    );
  }
}
