import 'package:netsales/core/enums/billing_feature_type.dart';
import 'package:netsales/features/billing/domain/entities/billing_resource_quota_entity.dart';

class BillingEntitlementFeatureEntity {
  const BillingEntitlementFeatureEntity({
    required this.featureKey,
    required this.name,
    required this.available,
    this.featureType = BillingFeatureType.unknown,
    this.configuredValue,
    this.unit,
    this.quota,
  });

  final String featureKey;
  final String name;
  final bool available;
  final BillingFeatureType featureType;
  final String? configuredValue;
  final String? unit;
  final BillingResourceQuotaEntity? quota;
}
