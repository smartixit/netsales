enum BillingTrialAdjustmentType {
  extend('EXTEND'),
  shorten('SHORTEN'),
  terminate('TERMINATE'),
  unknown('');

  const BillingTrialAdjustmentType(this.wireValue);

  final String wireValue;

  static BillingTrialAdjustmentType fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return BillingTrialAdjustmentType.unknown;
    return values.firstWhere(
      (type) => type.wireValue == value,
      orElse: () => BillingTrialAdjustmentType.unknown,
    );
  }
}
