import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_motion.dart';
import 'package:netsales/widgets/charts/analytics_hub/analytics_hub_models.dart';
import 'package:netsales/widgets/charts/analytics_hub/custom_analytics_date_filter_bar.dart';
import 'package:netsales/widgets/charts/analytics_hub/custom_analytics_donut_chart.dart';
import 'package:netsales/widgets/charts/analytics_hub/custom_analytics_metrics_ribbon.dart';
import 'package:netsales/widgets/charts/analytics_hub/custom_analytics_spline_chart.dart';

/// مركز التحليلات والمخططات المالية التفاعلي العام بأسلوب قيد المعتمد.
///
/// قابل لإعادة الاستخدام في أي وحدة أو مشروع عبر تمرير البيانات والتهيئة فقط.
class CustomAnalyticsHubCard extends StatelessWidget {
  const CustomAnalyticsHubCard({
    super.key,
    required this.seriesPoints,
    required this.distributionSlices,
    required this.ribbonMetrics,
    required this.datePresets,
    required this.selectedPresetId,
    required this.selectedMode,
    required this.onModeChanged,
    required this.onPresetSelected,
    this.onCustomRangeSelected,
    this.onResetFilter,
    this.activeFilterLabel,
    this.isCustomFilterActive = false,
    this.customRangeInitialFrom,
    this.customRangeInitialTo,
    this.centerMetricRatio = 0,
    this.isLoading = false,
    this.config = const AnalyticsHubConfig(),
  });

  final List<AnalyticsSeriesPoint> seriesPoints;
  final List<AnalyticsDistributionSlice> distributionSlices;
  final List<AnalyticsRibbonMetric> ribbonMetrics;
  final List<AnalyticsDatePresetOption> datePresets;
  final String selectedPresetId;
  final int selectedMode;
  final ValueChanged<int> onModeChanged;
  final ValueChanged<String> onPresetSelected;
  final void Function(DateTime from, DateTime to)? onCustomRangeSelected;
  final VoidCallback? onResetFilter;
  final String? activeFilterLabel;
  final bool isCustomFilterActive;
  final DateTime? customRangeInitialFrom;
  final DateTime? customRangeInitialTo;
  final double centerMetricRatio;
  final bool isLoading;
  final AnalyticsHubConfig config;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return LayoutBuilder(
      builder: (context, constraints) {
        // The hub contains stretch/flexible rows. Those children require a
        // finite horizontal constraint, even when the hub is embedded in an
        // unconstrained parent such as a horizontal viewport.
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;

        return SizedBox(
          width: availableWidth,
          child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2.w),
                      child: Row(
                        children: [
                          Icon(
                            Icons.insights_rounded,
                            size: 19.sp,
                            color: colors.primary,
                          ),
                          AppSpacing.hSm,
                          Expanded(
                            child: Text(
                              config.sectionTitle,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: colors.onSurface,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                          if (config.showLiveBadge)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                color: colors.success.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6.w,
                                    height: 6.w,
                                    decoration: BoxDecoration(
                                      color: colors.success,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    'مباشر',
                                    style: TextStyle(
                                      fontSize: 9.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: colors.success,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    AppSpacing.vSm,
                    Container(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(22.r),
                        border: Border.all(
                          color: colors.outlineVariant.withValues(alpha: 0.35),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colors.shadow.withValues(alpha: 0.04),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ChartModeSelector(
                            currentMode: selectedMode,
                            flowTitle: config.flowTabTitle,
                            flowSubtitle: config.flowTabSubtitle,
                            donutTitle: config.donutTabTitle,
                            donutSubtitle: config.donutTabSubtitle,
                            onModeChanged: onModeChanged,
                          ),
                          AppSpacing.vSm,
                          CustomAnalyticsDateFilterBar(
                            presets: datePresets,
                            selectedPresetId: selectedPresetId,
                            onPresetSelected: onPresetSelected,
                            onCustomRangeSelected: onCustomRangeSelected,
                            activeFilterLabel: activeFilterLabel,
                            isCustomFilterActive: isCustomFilterActive,
                            isLoading: isLoading,
                            onResetFilter: onResetFilter,
                            customRangeInitialFrom: customRangeInitialFrom,
                            customRangeInitialTo: customRangeInitialTo,
                            customRangePickerTitle: config.customRangePickerTitle,
                          ),
                          AppSpacing.vMd,
                          if (ribbonMetrics.isNotEmpty || isLoading) ...[
                            CustomAnalyticsMetricsRibbon(
                              metrics: ribbonMetrics,
                              isLoading: isLoading,
                            ),
                            AppSpacing.vSm,
                          ],
                          IndexedStack(
                            index: selectedMode.clamp(0, 1),
                            children: [
                              CustomAnalyticsSplineChart(
                                points: seriesPoints,
                                config: config,
                                isLoading: isLoading,
                              ),
                              CustomAnalyticsDonutChart(
                                slices: distributionSlices,
                                centerMetricRatio: centerMetricRatio,
                                config: config,
                                isLoading: isLoading,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
          ),
        );
      },
    );
  }
}

class _ChartModeSelector extends StatelessWidget {
  const _ChartModeSelector({
    required this.currentMode,
    required this.flowTitle,
    required this.flowSubtitle,
    required this.donutTitle,
    required this.donutSubtitle,
    required this.onModeChanged,
  });

  final int currentMode;
  final String flowTitle;
  final String flowSubtitle;
  final String donutTitle;
  final String donutSubtitle;
  final ValueChanged<int> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: EdgeInsets.all(3.5.w),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeOption(
              icon: Icons.show_chart_rounded,
              title: flowTitle,
              subtitle: flowSubtitle,
              isSelected: currentMode == 0,
              onTap: () {
                HapticFeedback.selectionClick();
                onModeChanged(0);
              },
            ),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: _ModeOption(
              icon: Icons.pie_chart_rounded,
              title: donutTitle,
              subtitle: donutSubtitle,
              isSelected: currentMode == 1,
              onTap: () {
                HapticFeedback.selectionClick();
                onModeChanged(1);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11.r),
      child: AnimatedContainer(
        duration: AppMotion.duration(context, AppMotion.fast),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: isSelected ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(11.r),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: colors.shadow.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17.sp,
              color: isSelected ? colors.primary : colors.onSurfaceVariant,
            ),
            SizedBox(width: 6.w),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: isSelected
                          ? colors.onSurface
                          : colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.sp,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
