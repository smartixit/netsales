import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/workspace/presentation/widgets/executive_metrics_grid.dart';
import 'package:netsales/widgets/dashboard_metrics/src/enums/dashboard_metric_tone.dart';
import 'package:netsales/widgets/dashboard_metrics/src/enums/dashboard_metric_variant.dart';
import 'package:netsales/widgets/dashboard_metrics/src/models/dashboard_metric_data.dart';
import 'package:netsales/widgets/charts/analytics_hub/analytics_hub_models.dart';
import 'package:netsales/widgets/charts/analytics_hub/custom_analytics_hub_card.dart';
import 'package:netsales/widgets/layouts/custom_refreshable_page.dart';

void main() {
  const seriesPoints = [
    AnalyticsSeriesPoint(
      label: 'Sat',
      periodKey: '2026-12-05',
      primaryValue: 125000,
      secondaryValue: 88000,
      tertiaryValue: 12000,
      netValue: 76000,
      count: 18,
    ),
    AnalyticsSeriesPoint(
      label: 'Sun',
      periodKey: '2026-12-06',
      primaryValue: 143000,
      secondaryValue: 102000,
      tertiaryValue: 15000,
      netValue: 87000,
      count: 21,
    ),
    AnalyticsSeriesPoint(
      label: 'Mon',
      periodKey: '2026-12-07',
      primaryValue: 118000,
      secondaryValue: 92000,
      tertiaryValue: 9000,
      netValue: 83000,
      count: 16,
    ),
  ];

  const distributionSlices = [
    AnalyticsDistributionSlice(
      id: 'cash',
      label: 'Cash',
      amount: 520000,
      icon: Icons.payments_outlined,
      colorRole: AnalyticsHubColorRole.success,
    ),
    AnalyticsDistributionSlice(
      id: 'wallet',
      label: 'Wallet',
      amount: 310000,
      icon: Icons.account_balance_wallet_outlined,
      colorRole: AnalyticsHubColorRole.primary,
    ),
    AnalyticsDistributionSlice(
      id: 'credit',
      label: 'Credit',
      amount: 180000,
      icon: Icons.receipt_long_outlined,
      colorRole: AnalyticsHubColorRole.warning,
    ),
  ];

  const ribbonMetrics = [
    AnalyticsRibbonMetric(
      label: 'Sales',
      valueText: '386,000',
      subValueText: '+8% from previous period',
      icon: Icons.trending_up_rounded,
      colorRole: AnalyticsHubColorRole.success,
      badgeText: '+8%',
    ),
    AnalyticsRibbonMetric(
      label: 'Collected',
      valueText: '282,000',
      subValueText: '73% collection rate',
      icon: Icons.account_balance_wallet_outlined,
      colorRole: AnalyticsHubColorRole.primary,
    ),
    AnalyticsRibbonMetric(
      label: 'Expenses',
      valueText: '36,000',
      subValueText: '9.3% of sales',
      icon: Icons.trending_down_rounded,
      colorRole: AnalyticsHubColorRole.warning,
    ),
  ];

  const datePresets = [
    AnalyticsDatePresetOption(
      id: 'today',
      label: 'Today',
      icon: Icons.today_rounded,
    ),
    AnalyticsDatePresetOption(
      id: 'week',
      label: 'This week',
      icon: Icons.date_range_rounded,
    ),
    AnalyticsDatePresetOption(
      id: 'month',
      label: 'This month',
      icon: Icons.calendar_month_rounded,
    ),
  ];


  const dashboardMetrics = [
    DashboardMetricData(
      id: 'sales',
      title: 'Sales',
      value: '386,000',
      variant: DashboardMetricVariant.standard,
      tone: DashboardMetricTone.success,
    ),
    DashboardMetricData(
      id: 'collected',
      title: 'Collected',
      value: '282,000',
      variant: DashboardMetricVariant.standard,
      tone: DashboardMetricTone.primary,
    ),
    DashboardMetricData(
      id: 'expenses',
      title: 'Expenses',
      value: '36,000',
      variant: DashboardMetricVariant.standard,
      tone: DashboardMetricTone.warning,
    ),
    DashboardMetricData(
      id: 'requests',
      title: 'Requests',
      value: '18',
      variant: DashboardMetricVariant.standard,
      tone: DashboardMetricTone.info,
    ),
  ];


  Widget buildHubCard({
    required bool isLoading,
    required int selectedMode,
  }) {
    return CustomAnalyticsHubCard(
      seriesPoints: isLoading ? const [] : seriesPoints,
      distributionSlices: isLoading ? const [] : distributionSlices,
      ribbonMetrics: isLoading ? const [] : ribbonMetrics,
      datePresets: datePresets,
      selectedPresetId: 'month',
      selectedMode: selectedMode,
      onModeChanged: (_) {},
      onPresetSelected: (_) {},
      onCustomRangeSelected: (_, _) {},
      centerMetricRatio: 73.1,
      isLoading: isLoading,
    );
  }

  Widget buildHarness({
    required bool isLoading,
    required int selectedMode,
    required Size viewport,
  }) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      builder: (context, child) => MaterialApp(
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(size: viewport),
            child: CustomRefreshablePage(
              embedded: true,
              maxContentWidth: 920,
              onRefresh: () async {},
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ExecutiveMetricsGrid(items: dashboardMetrics),
                  const SizedBox(height: 24),
                  buildHubCard(
                    isLoading: isLoading,
                    selectedMode: selectedMode,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void configureViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> expectHubLaidOut(
    WidgetTester tester, {
    required bool isLoading,
    required int selectedMode,
    required Size viewport,
  }) async {
    configureViewport(tester, viewport);
    await tester.pumpWidget(
      buildHarness(
        isLoading: isLoading,
        selectedMode: selectedMode,
        viewport: viewport,
      ),
    );
    await tester.pump(const Duration(milliseconds: 120));

    expect(tester.takeException(), isNull);
    final size = tester.getSize(find.byType(CustomAnalyticsHubCard));
    expect(size.width, greaterThan(0));
    expect(size.height, greaterThan(0));
    expect(size.height.isFinite, isTrue);
  }


  testWidgets(
    'analytics hub safely resolves width inside an unconstrained horizontal parent',
    (tester) async {
      const viewport = Size(375, 812);
      configureViewport(tester, viewport);
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          builder: (context, child) => MaterialApp(
            theme: AppThemes.light,
            darkTheme: AppThemes.dark,
            home: Scaffold(
              body: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: buildHubCard(isLoading: false, selectedMode: 0),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 120));

      expect(tester.takeException(), isNull);
      final size = tester.getSize(find.byType(CustomAnalyticsHubCard));
      expect(size.width, viewport.width);
      expect(size.width.isFinite, isTrue);
      expect(size.height.isFinite, isTrue);
    },
  );

  testWidgets(
    'analytics hub lays out its initial loading state inside workspace scrolling',
    (tester) async {
      await expectHubLaidOut(
        tester,
        isLoading: true,
        selectedMode: 0,
        viewport: const Size(375, 812),
      );
    },
  );

  testWidgets('flow chart lays out on the mobile viewport', (tester) async {
    await expectHubLaidOut(
      tester,
      isLoading: false,
      selectedMode: 0,
      viewport: const Size(375, 812),
    );
  });

  testWidgets('flow chart lays out on the wide workspace viewport', (
    tester,
  ) async {
    await expectHubLaidOut(
      tester,
      isLoading: false,
      selectedMode: 0,
      viewport: const Size(1100, 900),
    );
  });

  testWidgets('distribution chart lays out with data', (tester) async {
    await expectHubLaidOut(
      tester,
      isLoading: false,
      selectedMode: 1,
      viewport: const Size(375, 812),
    );
  });

  testWidgets('distribution chart lays out during refresh on a wide viewport', (
    tester,
  ) async {
    await expectHubLaidOut(
      tester,
      isLoading: true,
      selectedMode: 1,
      viewport: const Size(1100, 900),
    );
  });
}
