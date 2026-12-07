class BillingResourceQuotaEntity {
  const BillingResourceQuotaEntity({
    required this.used,
    required this.unlimited,
    required this.exhausted,
    this.limit,
    this.remaining,
    this.utilizationPercent,
  });

  final int used;
  final bool unlimited;
  final bool exhausted;
  final int? limit;
  final int? remaining;
  final double? utilizationPercent;
}
