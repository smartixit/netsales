/// نقطة واحدة في السلسلة الزمنية التحليلية للشبكة (من السيرفر).
class NetworkAnalyticsPointEntity {
  const NetworkAnalyticsPointEntity({
    required this.period,
    required this.granularity,
    required this.invoiceCount,
    required this.salesTotal,
    required this.paidAmount,
    required this.outstandingAmount,
    required this.expensesTotal,
    required this.netCashflow,
  });

  final String period;
  final String granularity;
  final int invoiceCount;
  final double salesTotal;
  final double paidAmount;
  final double outstandingAmount;
  final double expensesTotal;
  final double netCashflow;
}

/// ملخص الهيكل المالي الحقيقي للشبكة خلال الفترة (من السيرفر).
class NetworkFinancialBreakdownEntity {
  const NetworkFinancialBreakdownEntity({
    required this.salesTotal,
    required this.collectedAmount,
    required this.outstandingAmount,
    required this.expensesAmount,
    required this.netCashflow,
    required this.collectionRate,
    required this.expenseRatio,
  });

  final double salesTotal;
  final double collectedAmount;
  final double outstandingAmount;
  final double expensesAmount;
  final double netCashflow;
  final double collectionRate;
  final double expenseRatio;
}
