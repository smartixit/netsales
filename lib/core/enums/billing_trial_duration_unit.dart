enum BillingTrialDurationUnit {
  hour('HOUR'),
  day('DAY'),
  week('WEEK'),
  month('MONTH'),
  unknown('');

  const BillingTrialDurationUnit(this.wireValue);

  final String wireValue;

  static BillingTrialDurationUnit fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return BillingTrialDurationUnit.unknown;
    return values.firstWhere(
      (unit) => unit.wireValue == value,
      orElse: () => BillingTrialDurationUnit.unknown,
    );
  }
}
