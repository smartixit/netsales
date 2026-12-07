enum BillingTrialRedemptionScope {
  network('NETWORK'),
  billingAccount('BILLING_ACCOUNT'),
  product('PRODUCT'),
  unknown('');

  const BillingTrialRedemptionScope(this.wireValue);

  final String wireValue;

  static BillingTrialRedemptionScope fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return BillingTrialRedemptionScope.unknown;
    return values.firstWhere(
      (scope) => scope.wireValue == value,
      orElse: () => BillingTrialRedemptionScope.unknown,
    );
  }
}
