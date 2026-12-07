import 'package:netsales/core/enums/billing_feature_type.dart';
import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/data/models/billing_resource_quota_model.dart';
import 'package:netsales/features/billing/domain/entities/billing_entitlement_feature_entity.dart';

class BillingEntitlementFeatureModel extends BillingEntitlementFeatureEntity {
  const BillingEntitlementFeatureModel({
    required super.featureKey,
    required super.name,
    required super.available,
    super.featureType,
    super.configuredValue,
    super.unit,
    super.quota,
  });

  factory BillingEntitlementFeatureModel.fromJson(Map<String, dynamic> json) {
    final rawQuota = BillingModelValues.map(json['quota']);
    return BillingEntitlementFeatureModel(
      featureKey: BillingModelValues.requiredString(json['feature_key']),
      name: BillingModelValues.requiredString(
        json['name'],
        fallback: BillingModelValues.requiredString(json['feature_key']),
      ),
      available: BillingModelValues.boolean(json['available']),
      featureType: BillingFeatureType.fromWire(
        BillingModelValues.string(json['feature_type']),
      ),
      configuredValue: BillingModelValues.displayValue(json['configured_value']),
      unit: BillingModelValues.string(json['unit']),
      quota: rawQuota.isEmpty ? null : BillingResourceQuotaModel.fromJson(rawQuota),
    );
  }
}
