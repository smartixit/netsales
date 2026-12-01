import 'package:netsales/widgets/charts/charting.dart';
import 'package:netsales/widgets/dashboard_metrics/dashboard_metrics.dart';

typedef NetworkSalesTrendSummary = ({
  String totalSales,
  int invoiceCount,
  double growthRate,
});

class NetworkWorkspaceDashboardViewModel {
  const NetworkWorkspaceDashboardViewModel({
    required this.showSalesSection,
    required this.pendingRequestsCount,
    required this.salesTrendSummary,
    required this.salesChartDefinition,
    required this.kpiMetrics,
    this.analyticsPoints = const <AnalyticsSeriesPoint>[],
    this.distributionSlices = const <AnalyticsDistributionSlice>[],
    this.ribbonMetrics = const <AnalyticsRibbonMetric>[],
    this.collectionRate = 0,
  });

  final bool showSalesSection;
  final int? pendingRequestsCount;
  final NetworkSalesTrendSummary salesTrendSummary;
  final ChartDefinition salesChartDefinition;
  final List<DashboardMetricData> kpiMetrics;
  final List<AnalyticsSeriesPoint> analyticsPoints;
  final List<AnalyticsDistributionSlice> distributionSlices;
  final List<AnalyticsRibbonMetric> ribbonMetrics;
  final double collectionRate;
}
