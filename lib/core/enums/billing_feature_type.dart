enum BillingFeatureType {
  boolean('BOOLEAN'),
  resourceLimit('RESOURCE_LIMIT'),
  metered('METERED'),
  text('TEXT'),
  json('JSON'),
  unknown('');

  const BillingFeatureType(this.wireValue);

  final String wireValue;

  static BillingFeatureType fromWire(String? rawValue) {
    final value = rawValue?.trim();
    if (value == null || value.isEmpty) return BillingFeatureType.unknown;
    return values.firstWhere(
      (type) => type.wireValue == value,
      orElse: () => BillingFeatureType.unknown,
    );
  }
}
