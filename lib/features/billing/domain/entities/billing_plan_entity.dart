import 'package:netsales/features/billing/domain/entities/billing_plan_feature_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_price_entity.dart';

class BillingPlanEntity {
  const BillingPlanEntity({
    required this.planId,
    required this.planKey,
    required this.name,
    this.description,
    this.isPublic = false,
    this.isActive = false,
    this.versionNumber,
    this.prices = const [],
    this.features = const [],
  });

  final int planId;
  final String planKey;
  final String name;
  final String? description;
  final bool isPublic;
  final bool isActive;
  final int? versionNumber;
  final List<BillingPlanPriceEntity> prices;
  final List<BillingPlanFeatureEntity> features;
}
