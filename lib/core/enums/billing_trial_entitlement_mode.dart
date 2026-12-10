enum BillingTrialEntitlementMode {
  fullPlan('FULL_PLAN', 'كامل مزايا الخطة'),
  restricted('RESTRICTED', 'مزايا محددة'),
  none('NONE', 'دون مزايا تشغيلية'),
  unknown('UNKNOWN', 'نمط استحقاق غير معروف');

  const BillingTrialEntitlementMode(this.wireValue, this.label);

  final String wireValue;
  final String label;

  static BillingTrialEntitlementMode fromWire(String? raw) {
    if (raw == null) return BillingTrialEntitlementMode.unknown;
    final value = raw.trim().toUpperCase();
    return values.firstWhere(
      (mode) => mode.wireValue == value,
      orElse: () => BillingTrialEntitlementMode.unknown,
    );
  }
}
