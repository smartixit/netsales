import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/data/models/billing_plan_feature_model.dart';
import 'package:netsales/features/billing/data/models/billing_plan_price_model.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_entity.dart';

class BillingPlanModel extends BillingPlanEntity {
  const BillingPlanModel({
    required super.planId,
    required super.planKey,
    required super.name,
    super.description,
    super.isPublic,
    super.isActive,
    super.versionNumber,
    super.prices,
    super.features,
  });

  factory BillingPlanModel.fromJson(Map<String, dynamic> json) {
    final version = BillingModelValues.map(json['current_version']);
    final prices = BillingModelValues.maps(version['prices'])
        .map(BillingPlanPriceModel.fromJson)
        .toList(growable: false);
    final features = BillingModelValues.maps(version['features'])
        .map(BillingPlanFeatureModel.fromJson)
        .toList(growable: false);

    return BillingPlanModel(
      planId: BillingModelValues.integer(json['plan_id']),
      planKey: BillingModelValues.requiredString(json['plan_key']),
      name: BillingModelValues.requiredString(json['name']),
      description: BillingModelValues.string(json['description']),
      isPublic: BillingModelValues.boolean(json['is_public']),
      isActive: BillingModelValues.boolean(json['is_active']),
      versionNumber: BillingModelValues.integer(
        version['version_number'],
        fallback: 0,
      ),
      prices: prices,
      features: features,
    );
  }
}
