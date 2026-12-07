enum BillingTrialEndBehavior {
  createInvoice('CREATE_INVOICE'),
  expire('EXPIRE'),
  unknown('');

  const BillingTrialEndBehavior(this.wireValue);

  final String wireValue;

  static BillingTrialEndBehavior fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return BillingTrialEndBehavior.unknown;
    return values.firstWhere(
      (behavior) => behavior.wireValue == value,
      orElse: () => BillingTrialEndBehavior.unknown,
    );
  }
}
