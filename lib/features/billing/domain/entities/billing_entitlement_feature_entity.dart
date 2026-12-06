import 'package:netsales/features/billing/domain/entities/billing_resource_quota_entity.dart';

class BillingEntitlementFeatureEntity {
  const BillingEntitlementFeatureEntity({
    required this.featureKey,
    required this.name,
    required this.available,
    this.featureType,
    this.configuredValue,
    this.unit,
    this.quota,
  });

  final String featureKey;
  final String name;
  final bool available;
  final String? featureType;
  final Object? configuredValue;
  final String? unit;
  final BillingResourceQuotaEntity? quota;
}
