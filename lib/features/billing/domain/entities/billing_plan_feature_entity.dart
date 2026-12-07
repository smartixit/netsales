class BillingPlanFeatureEntity {
  const BillingPlanFeatureEntity({
    required this.featureKey,
    required this.name,
    required this.featureType,
    this.value,
    this.unit,
    this.aggregation,
    this.resetPeriod,
    this.overageBehavior,
    this.configuration,
  });

  final String featureKey;
  final String name;
  final String featureType;
  final Object? value;
  final String? unit;
  final String? aggregation;
  final String? resetPeriod;
  final String? overageBehavior;
  final Map<String, Object?>? configuration;
}
