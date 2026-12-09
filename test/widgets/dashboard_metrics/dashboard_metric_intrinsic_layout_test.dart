import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/charts/analytics_hub/analytics_hub_models.dart';
import 'package:netsales/widgets/charts/analytics_hub/custom_analytics_metrics_ribbon.dart';
import 'package:netsales/widgets/dashboard_metrics/dashboard_metrics.dart';

void main() {
  Widget harness(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, _) => MaterialApp(
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        home: Scaffold(
          body: Center(child: SizedBox(width: 480, child: child)),
        ),
      ),
    );
  }

  const gridMetrics = [
    DashboardMetricData(
      id: 'sales',
      title: 'Sales',
      value: '120',
      variant: DashboardMetricVariant.standard,
    ),
    DashboardMetricData(
      id: 'invoices',
      title: 'Invoices',
      value: '45',
      variant: DashboardMetricVariant.standard,
    ),
  ];

  const ribbonMetric = AnalyticsRibbonMetric(
    label: 'Collected',
    valueText: '120,000',
    subValueText: 'Updated today',
    icon: Icons.account_balance_wallet_outlined,
    badgeText: '+12%',
  );

  testWidgets(
    'dashboard metric grid renders loading cards without intrinsic queries',
    (tester) async {
      await tester.pumpWidget(
        harness(
          const DashboardMetricGrid(
            metrics: gridMetrics,
            state: DashboardMetricState.loading,
            minimumCardWidth: 180,
            maximumColumns: 2,
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(DashboardMetricCard), findsNWidgets(2));
      expect(
        tester.getSize(find.byType(DashboardMetricCard).first).height,
        tester.getSize(find.byType(DashboardMetricCard).last).height,
      );
    },
  );

  testWidgets('analytics ribbon renders initial loading placeholders safely', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(const CustomAnalyticsMetricsRibbon(metrics: [], isLoading: true)),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('analytics ribbon renders refreshing placeholders safely', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        const CustomAnalyticsMetricsRibbon(
          metrics: [ribbonMetric],
          isLoading: true,
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
