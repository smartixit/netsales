import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/workspace/domain/entities/network_analytics_entities.dart';
import 'package:netsales/features/workspace/domain/entities/network_expenses_metrics_entity.dart';
import 'package:netsales/features/workspace/domain/entities/network_packages_metrics_entity.dart';
import 'package:netsales/features/workspace/domain/entities/network_points_of_sale_metrics_entity.dart';
import 'package:netsales/features/workspace/domain/entities/network_requests_metrics_entity.dart';
import 'package:netsales/features/workspace/domain/entities/network_sales_metrics_entity.dart';
import 'package:netsales/features/workspace/domain/entities/network_sales_trend_point_entity.dart';
import 'package:netsales/features/workspace/domain/entities/network_workspace_overview_entity.dart';
import 'package:netsales/features/workspace/presentation/mappers/network_workspace_dashboard_mapper.dart';
import 'package:netsales/widgets/charts/analytics_hub/analytics_hub_models.dart';

void main() {
  group('NetworkWorkspaceDashboardMapper', () {
    test('maps only supported operational metrics and sales trend', () {
      final overview = NetworkWorkspaceOverviewEntity(
        networkId: 7,
        networkName: 'شبكة صنعاء',
        generatedAt: '2026-11-16T10:00:00Z',
        periodKey: '30d',
        timezone: 'Asia/Aden',
        periodDays: 30,
        periodFrom: '2026-10-18T00:00:00+03:00',
        periodTo: '2026-11-16T10:00:00+03:00',
        sales: const NetworkSalesMetricsEntity(
          totalAmount: '2500.00',
          invoiceCount: 2,
          growthRate: 12.5,
          trend: [
            NetworkSalesTrendPointEntity(
              date: '2026-11-15',
              totalAmount: 2500,
              invoiceCount: 1,
            ),
          ],
        ),
        pointsOfSale: const NetworkPointsOfSaleMetricsEntity(
          total: 5,
          active: 4,
          inactive: 1,
        ),
        requests: const NetworkRequestsMetricsEntity(
          total: 3,
          pending: 2,
          approved: 1,
          rejected: 0,
          cancelled: 0,
        ),
        packages: const NetworkPackagesMetricsEntity(
          total: 4,
          active: 3,
          inactive: 1,
        ),
        expenses: const NetworkExpensesMetricsEntity(
          count: 1,
          totalAmount: '300.00',
        ),
        financialBreakdown: const NetworkFinancialBreakdownEntity(
          salesTotal: 2500,
          collectedAmount: 2000,
          outstandingAmount: 500,
          expensesAmount: 1875,
          netCashflow: 625,
          collectionRate: 80,
          expenseRatio: 75,
        ),
        analyticsTrend: [
          const NetworkAnalyticsPointEntity(
            period: '2026-11-15',
            granularity: 'day',
            invoiceCount: 2,
            salesTotal: 2500,
            paidAmount: 2000,
            outstandingAmount: 500,
            expensesTotal: 1875,
            netCashflow: 625,
          ),
        ],
        recentPendingRequests: const [],
      );

      final result = NetworkWorkspaceDashboardMapper.map(overview);

      expect(result.showSalesSection, isTrue);
      expect(result.pendingRequestsCount, 2);
      expect(result.salesTrendSummary.invoiceCount, 2);
      expect(result.salesTrendSummary.totalSales, '2,500.00');
      expect(result.kpiMetrics, hasLength(4));
      expect(
        result.kpiMetrics.map((metric) => metric.id),
        containsAll(['sales', 'packages', 'requests', 'pos']),
      );
      expect(
        result.kpiMetrics.map((metric) => metric.id),
        isNot(contains('wallet')),
      );
      expect(result.salesChartDefinition.state.name, 'data');
      expect(result.distributionSlices, hasLength(3));
      expect(
        result.distributionSlices.map((slice) => slice.colorRole),
        [
          AnalyticsHubColorRole.success,
          AnalyticsHubColorRole.accent,
          AnalyticsHubColorRole.warning,
        ],
      );
      expect(
        result.distributionSlices.every((slice) => slice.color == null),
        isTrue,
      );
      expect(result.ribbonMetrics, hasLength(3));
      expect(
        result.ribbonMetrics.map((metric) => metric.colorRole),
        [
          AnalyticsHubColorRole.info,
          AnalyticsHubColorRole.danger,
          AnalyticsHubColorRole.success,
        ],
      );
      expect(
        result.ribbonMetrics.every((metric) => metric.accentColor == null),
        isTrue,
      );
    });

    test('returns an empty presentation model when overview is absent', () {
      final result = NetworkWorkspaceDashboardMapper.map(null);

      expect(result.showSalesSection, isFalse);
      expect(result.pendingRequestsCount, isNull);
      expect(result.kpiMetrics, isEmpty);
      expect(result.salesChartDefinition.state.name, 'empty');
    });
  });
}
