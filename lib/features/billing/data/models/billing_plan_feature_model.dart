import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_feature_entity.dart';

class BillingPlanFeatureModel extends BillingPlanFeatureEntity {
  const BillingPlanFeatureModel({
    required super.featureKey,
    required super.name,
    required super.featureType,
    super.value,
    super.unit,
    super.aggregation,
    super.resetPeriod,
    super.overageBehavior,
    super.configuration,
  });

  factory BillingPlanFeatureModel.fromJson(Map<String, dynamic> json) =>
      BillingPlanFeatureModel(
        featureKey: BillingModelValues.requiredString(json['feature_key']),
        name: BillingModelValues.requiredString(json['name']),
        featureType: BillingModelValues.requiredString(json['feature_type']),
        value: json['value'],
        unit: BillingModelValues.string(json['unit']),
        aggregation: BillingModelValues.string(json['aggregation']),
        resetPeriod: BillingModelValues.string(json['reset_period']),
        overageBehavior: BillingModelValues.string(json['overage_behavior']),
        configuration: json['configuration'] is Map
            ? BillingModelValues.map(json['configuration'])
            : null,
      );
}
