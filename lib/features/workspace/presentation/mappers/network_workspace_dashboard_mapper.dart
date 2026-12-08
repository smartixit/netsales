import 'package:flutter/material.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/features/workspace/domain/entities/network_analytics_entities.dart';
import 'package:netsales/features/workspace/domain/entities/network_expenses_metrics_entity.dart';
import 'package:netsales/features/workspace/domain/entities/network_packages_metrics_entity.dart';
import 'package:netsales/features/workspace/domain/entities/network_points_of_sale_metrics_entity.dart';
import 'package:netsales/features/workspace/domain/entities/network_requests_metrics_entity.dart';
import 'package:netsales/features/workspace/domain/entities/network_sales_metrics_entity.dart';
import 'package:netsales/features/workspace/domain/entities/network_wallet_metrics_entity.dart';
import 'package:netsales/features/workspace/domain/entities/network_workspace_overview_entity.dart';
import 'package:netsales/features/workspace/presentation/models/network_workspace_dashboard_view_model.dart';
import 'package:netsales/widgets/charts/analytics_hub/analytics_hub_models.dart';
import 'package:netsales/widgets/charts/charting.dart';
import 'package:netsales/widgets/dashboard_metrics/dashboard_metrics.dart';

class NetworkWorkspaceDashboardMapper {
  const NetworkWorkspaceDashboardMapper._();

  static NetworkWorkspaceDashboardViewModel map(
    NetworkWorkspaceOverviewEntity? overview,
  ) {
    if (overview == null) return _empty();

    final sales = overview.sales;
    final pointsOfSale = overview.pointsOfSale;
    final requests = overview.requests;
    final packages = overview.packages;
    final expenses = overview.expenses;

    final points =
        sales?.trend
            .map(
              (point) => ChartDataPoint(
                x: _formatChartDate(point.date),
                y: point.totalAmount,
              ),
            )
            .toList(growable: false) ??
        const <ChartDataPoint>[];

    final analyticsPoints = _mapAnalyticsPoints(overview.analyticsTrend);
    final distributionSlices = _mapDistributionSlices(
      overview.financialBreakdown,
    );
    final ribbonMetrics = _mapRibbonMetrics(
      points: analyticsPoints,
      breakdown: overview.financialBreakdown,
    );

    return NetworkWorkspaceDashboardViewModel(
      showSalesSection:
          sales != null ||
          expenses != null ||
          analyticsPoints.isNotEmpty ||
          distributionSlices.isNotEmpty,
      pendingRequestsCount: requests?.pending,
      salesTrendSummary: (
        totalSales: sales == null
            ? ''
            : AmountFormatter.format(sales.totalAmount),
        invoiceCount: sales?.invoiceCount ?? 0,
        growthRate: sales?.growthRate ?? 0,
      ),
      salesChartDefinition: ChartDefinition(
        family: ChartFamily.cartesian,
        type: ChartType.splineArea,
        series: [
          ChartSeries(
            id: 'sales_trend',
            name: 'المبيعات',
            data: points,
            strokeWidth: 2.8,
            opacity: 0.22,
          ),
        ],
        options: const ChartOptions(
          showMarkers: true,
          showTooltip: true,
          enableTrackball: false,
          showMajorGridLines: false,
        ),
        state: points.isEmpty ? ChartState.empty : ChartState.data,
        stateMessage: points.isEmpty
            ? 'لا توجد بيانات مبيعات لهذه الفترة'
            : null,
      ),
      kpiMetrics: _mapMetrics(
        pointsOfSale: pointsOfSale,
        requests: requests,
        packages: packages,
        sales: sales,
        expenses: expenses,
        wallet: overview.wallet,
      ),
      analyticsPoints: analyticsPoints,
      distributionSlices: distributionSlices,
      ribbonMetrics: ribbonMetrics,
      collectionRate: overview.financialBreakdown?.collectionRate ?? 0,
    );
  }

  static List<AnalyticsSeriesPoint> _mapAnalyticsPoints(
    List<NetworkAnalyticsPointEntity> rawPoints,
  ) {
    return rawPoints
        .map(
          (point) => AnalyticsSeriesPoint(
            label: _formatAnalyticsPeriodLabel(point.period, point.granularity),
            periodKey: point.period,
            primaryValue: point.salesTotal,
            secondaryValue: point.paidAmount,
            tertiaryValue: point.expensesTotal,
            netValue: point.netCashflow,
            count: point.invoiceCount,
          ),
        )
        .toList(growable: false);
  }

  static List<AnalyticsDistributionSlice> _mapDistributionSlices(
    NetworkFinancialBreakdownEntity? breakdown,
  ) {
    if (breakdown == null) return const <AnalyticsDistributionSlice>[];
    return [
      if (breakdown.collectedAmount > 0)
        AnalyticsDistributionSlice(
          id: 'collected',
          label: 'المحصّل النقدي',
          amount: breakdown.collectedAmount,
          colorRole: AnalyticsHubColorRole.success,
          icon: Icons.payments_rounded,
        ),
      if (breakdown.outstandingAmount > 0)
        AnalyticsDistributionSlice(
          id: 'outstanding',
          label: 'المستحق الآجل',
          amount: breakdown.outstandingAmount,
          colorRole: AnalyticsHubColorRole.accent,
          icon: Icons.account_balance_wallet_outlined,
        ),
      if (breakdown.expensesAmount > 0)
        AnalyticsDistributionSlice(
          id: 'expenses',
          label: 'المصروفات',
          amount: breakdown.expensesAmount,
          colorRole: AnalyticsHubColorRole.warning,
          icon: Icons.receipt_long_rounded,
        ),
    ];
  }

  static List<AnalyticsRibbonMetric> _mapRibbonMetrics({
    required List<AnalyticsSeriesPoint> points,
    required NetworkFinancialBreakdownEntity? breakdown,
  }) {
    if (points.isEmpty && breakdown == null) {
      return const <AnalyticsRibbonMetric>[];
    }

    final peak = points.isNotEmpty
        ? points.reduce(
            (curr, next) => next.primaryValue > curr.primaryValue ? next : curr,
          )
        : null;
    final totalSales =
        breakdown?.salesTotal ??
        points.fold<double>(0, (sum, p) => sum + p.primaryValue);
    final peakRatio = (totalSales > 0 && peak != null)
        ? ((peak.primaryValue / totalSales) * 100).round()
        : 0;

    final expenseRatio = breakdown?.expenseRatio ?? 0.0;
    final isHealthyExpense = expenseRatio <= 45;
    final expenseStatus = isHealthyExpense
        ? 'إنفاق متوازن'
        : (expenseRatio <= 70 ? 'إنفاق متوسط' : 'إنفاق مرتفع');

    final avgSales = points.isNotEmpty
        ? totalSales / points.length
        : totalSales;
    final netCashflow = breakdown?.netCashflow ?? 0.0;
    final collectionRate = breakdown?.collectionRate ?? 0.0;

    return [
      AnalyticsRibbonMetric(
        label: 'ذروة المبيعات',
        valueText: AmountFormatter.formatValue(
          peak?.primaryValue ?? totalSales,
          decimalPlaces: 0,
        ),
        subValueText: peak?.label ?? 'الفترة الحالية',
        unit: 'ر.ي',
        badgeText: peakRatio > 0 ? '$peakRatio%' : null,
        icon: Icons.auto_graph_rounded,
        colorRole: AnalyticsHubColorRole.info,
      ),
      AnalyticsRibbonMetric(
        label: 'نسبة المصاريف',
        valueText: '${expenseRatio.toStringAsFixed(1)}%',
        subValueText: expenseStatus,
        badgeText: isHealthyExpense ? 'ممتاز' : 'تنبيه',
        icon: Icons.balance_rounded,
        colorRole: isHealthyExpense
            ? AnalyticsHubColorRole.success
            : (expenseRatio <= 70
                  ? AnalyticsHubColorRole.warning
                  : AnalyticsHubColorRole.danger),
      ),
      AnalyticsRibbonMetric(
        label: points.length > 1 ? 'متوسط الفترة' : 'صافي التدفق',
        valueText: AmountFormatter.formatValue(
          points.length > 1 ? avgSales : netCashflow,
          decimalPlaces: 0,
        ),
        subValueText: 'تحصيل ${collectionRate.toStringAsFixed(1)}%',
        unit: 'ر.ي',
        badgeText: netCashflow >= 0 ? 'موجب' : 'عجز',
        icon: Icons.savings_rounded,
        colorRole: netCashflow >= 0
            ? AnalyticsHubColorRole.success
            : AnalyticsHubColorRole.danger,
      ),
    ];
  }

  static String _formatAnalyticsPeriodLabel(String raw, String granularity) {
    if (granularity == 'month') {
      final parts = raw.split('-');
      if (parts.length == 2) {
        final year = int.tryParse(parts[0]);
        final month = int.tryParse(parts[1]);
        if (year != null && month != null) {
          return DateFormatter.monthName(DateTime(year, month));
        }
      }
      return raw;
    }
    return _formatChartDate(raw);
  }

  static NetworkWorkspaceDashboardViewModel _empty() =>
      NetworkWorkspaceDashboardViewModel(
        showSalesSection: false,
        pendingRequestsCount: null,
        salesTrendSummary: (totalSales: '', invoiceCount: 0, growthRate: 0),
        salesChartDefinition: ChartDefinition(
          family: ChartFamily.cartesian,
          type: ChartType.splineArea,
          series: const [],
          options: const ChartOptions(
            showMarkers: true,
            showTooltip: true,
            enableTrackball: false,
            showMajorGridLines: false,
          ),
          state: ChartState.empty,
          stateMessage: 'لا توجد بيانات مبيعات لهذه الفترة',
        ),
        kpiMetrics: const [],
      );

  static List<DashboardMetricData> _mapMetrics({
    required NetworkPointsOfSaleMetricsEntity? pointsOfSale,
    required NetworkRequestsMetricsEntity? requests,
    required NetworkPackagesMetricsEntity? packages,
    required NetworkSalesMetricsEntity? sales,
    required NetworkExpensesMetricsEntity? expenses,
    required NetworkWalletMetricsEntity? wallet,
  }) {
    final items = <DashboardMetricData>[];

    // 1. مبيعات اليوم أو فواتير المبيعات
    if (sales != null) {
      if (sales.todaySales != null) {
        final today = sales.todaySales!;
        final isPositive = today.growthRate >= 0;
        final growthSign = isPositive ? '+' : '';
        items.add(
          DashboardMetricData(
            id: 'today_sales',
            title: 'مبيعات اليوم',
            value: AmountFormatter.format(today.amount),
            unit: 'ر.ي',
            icon: Icons.trending_up_rounded,
            tone: isPositive
                ? DashboardMetricTone.success
                : DashboardMetricTone.warning,
            variant: DashboardMetricVariant.trend,
            trend: DashboardMetricTrend(
              direction: today.growthRate > 0
                  ? DashboardMetricDirection.increase
                  : (today.growthRate < 0
                        ? DashboardMetricDirection.decrease
                        : DashboardMetricDirection.unchanged),
              tone: isPositive
                  ? DashboardMetricTone.success
                  : DashboardMetricTone.danger,
              valueLabel: '$growthSign${today.growthRate.toStringAsFixed(1)}%',
              comparisonLabel: '',
            ),
            description: '${today.invoiceCount} فاتورة صادرة',
            tooltip:
                'مقارنة بالأمس (${AmountFormatter.format(today.yesterdayAmount)})',
          ),
        );
      } else {
        items.add(
          DashboardMetricData(
            id: 'sales',
            title: 'فواتير المبيعات',
            value: AmountFormatter.format(sales.totalAmount),
            unit: 'ر.ي',
            icon: Icons.receipt_long_rounded,
            tone: DashboardMetricTone.success,
            variant: DashboardMetricVariant.standard,
            description: '${sales.invoiceCount} فاتورة',
          ),
        );
      }
    }

    // 2. رصيد محفظة الشبكة أو كتالوج الباقات
    if (wallet != null) {
      final String walletDesc;
      if (wallet.todayCashCollected.isNotEmpty &&
          wallet.todayCashCollected != '0.00') {
        walletDesc =
            'تحصيل اليوم: ${AmountFormatter.format(wallet.todayCashCollected)}';
      } else {
        walletDesc = wallet.isActive ? 'السيولة المتاحة' : 'المحفظة مجمدة';
      }

      items.add(
        DashboardMetricData(
          id: 'wallet',
          title: 'رصيد المحفظة',
          value: AmountFormatter.format(wallet.balance),
          unit: 'ر.ي',
          icon: Icons.account_balance_wallet_rounded,
          tone: DashboardMetricTone.primary,
          variant: DashboardMetricVariant.standard,
          description: walletDesc,
        ),
      );
    } else if (packages != null) {
      items.add(
        DashboardMetricData(
          id: 'packages',
          title: 'كتالوج الباقات',
          value: packages.total.toString(),
          unit: 'باقة',
          icon: Icons.widgets_rounded,
          tone: DashboardMetricTone.info,
          variant: DashboardMetricVariant.standard,
          description: 'باقات نشطة: ${packages.active}',
        ),
      );
    }

    // 3. طلبات التوريد (Procurement Requests)
    if (requests != null) {
      items.add(
        DashboardMetricData(
          id: 'requests',
          title: 'طلبات التوريد',
          value: requests.total.toString(),
          unit: 'طلب',
          icon: Icons.inbox_rounded,
          tone: DashboardMetricTone.warning,
          variant: DashboardMetricVariant.standard,
          description: 'بانتظار الاعتماد ${requests.pending}',
        ),
      );
    }

    // 4. نقاط البيع (Points of Sale)
    if (pointsOfSale != null) {
      items.add(
        DashboardMetricData(
          id: 'pos',
          title: 'نقاط البيع',
          value: pointsOfSale.total.toString(),
          unit: 'نقطة',
          icon: Icons.storefront_rounded,
          tone: DashboardMetricTone.primary,
          variant: DashboardMetricVariant.standard,
          description:
              'نشطة ${pointsOfSale.active} · غير نشطة ${pointsOfSale.inactive}',
        ),
      );
    }

    return List.unmodifiable(items);
  }

  static String _formatChartDate(String rawDate) {
    if (rawDate.length < 10) return rawDate;
    final parts = rawDate.split('-');
    return parts.length < 3 ? rawDate : '${parts[2]}/${parts[1]}';
  }
}
