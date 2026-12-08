import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/widgets/charts/analytics_hub/analytics_hub_models.dart';
import 'package:netsales/widgets/feedback/custom_skeleton_shimmer.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

/// مخطط مسار التدفق الانسيابي متعدد الطبقات بأسلوب قيد المعتمد.
class CustomAnalyticsSplineChart extends StatefulWidget {
  const CustomAnalyticsSplineChart({
    super.key,
    required this.points,
    this.config = const AnalyticsHubConfig(),
    this.isLoading = false,
  });

  final List<AnalyticsSeriesPoint> points;
  final AnalyticsHubConfig config;
  final bool isLoading;

  @override
  State<CustomAnalyticsSplineChart> createState() =>
      _CustomAnalyticsSplineChartState();
}

class _CustomAnalyticsSplineChartState
    extends State<CustomAnalyticsSplineChart> {
  final ValueNotifier<int> _selectedIndexNotifier = ValueNotifier<int>(-1);

  TrackballBehavior? _trackballBehavior;
  Color? _trackballColor;

  TrackballBehavior _createTrackballBehavior(Color color) {
    return TrackballBehavior(
      enable: true,
      activationMode: ActivationMode.singleTap,
      tooltipDisplayMode: TrackballDisplayMode.nearestPoint,
      shouldAlwaysShow: false,
      hideDelay: 3000,
      builder: _buildTrackballTooltip,
      lineType: TrackballLineType.vertical,
      lineColor: color.withValues(alpha: 0.6),
      lineWidth: 1.2,
      lineDashArray: const <double>[4, 4],
      markerSettings: const TrackballMarkerSettings(
        markerVisibility: TrackballVisibilityMode.visible,
        width: 7,
        height: 7,
        borderWidth: 1.5,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextColor = context.colors.info;
    if (_trackballBehavior == null || _trackballColor != nextColor) {
      _trackballBehavior?.hide();
      _trackballColor = nextColor;
      _trackballBehavior = _createTrackballBehavior(nextColor);
    }
  }

  @override
  void didUpdateWidget(covariant CustomAnalyticsSplineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedIndexNotifier.value >= widget.points.length) {
      _selectedIndexNotifier.value = -1;
    }
  }

  @override
  void dispose() {
    _selectedIndexNotifier.dispose();
    _trackballBehavior?.hide();
    super.dispose();
  }

  Widget _buildTrackballTooltip(
    BuildContext context,
    TrackballDetails details,
  ) {
    final index =
        details.pointIndex ??
        details.groupingModeInfo?.currentPointIndices.firstOrNull;
    if (index == null || index < 0 || index >= widget.points.length) {
      return const SizedBox.shrink();
    }
    return _TooltipCard(
      point: widget.points[index],
      config: widget.config,
    );
  }

  ChartAxisLabel _formatCompactAxisLabel(AxisLabelRenderDetails details) {
    final val = details.value.toDouble();
    final absVal = val.abs();
    final sign = val < 0 ? '-' : '';

    if (absVal >= 1000000) {
      return ChartAxisLabel(
        '$sign${(absVal / 1000000).toStringAsFixed(1)}M',
        details.textStyle,
      );
    } else if (absVal >= 1000) {
      return ChartAxisLabel(
        '$sign${(absVal / 1000).toStringAsFixed(0)}K',
        details.textStyle,
      );
    }
    return ChartAxisLabel(val.toStringAsFixed(0), details.textStyle);
  }

  void _handlePointTap(ChartPointDetails details) {
    final index = details.pointIndex ?? -1;
    if (index < 0 || index >= widget.points.length) return;
    HapticFeedback.selectionClick();
    _selectedIndexNotifier.value = index;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final trackballBehavior = _trackballBehavior!;

    if (widget.isLoading) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomSkeletonShimmer(
            child: Container(
              height: 250.h,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
            ),
          ),
          AppSpacing.vSm,
          SizedBox(
            height: 34.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 6,
              separatorBuilder: (_, _) => SizedBox(width: 6.w),
              itemBuilder: (_, _) => CustomSkeletonShimmer(
                child: Container(
                  width: 58.w,
                  height: 34.h,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (widget.points.isEmpty) {
      return SizedBox(
        height: 220.h,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.event_busy_rounded,
                size: 38.sp,
                color: colors.outlineVariant.withValues(alpha: 0.7),
              ),
              AppSpacing.vSm,
              Text(
                widget.config.splineEmptyMessage,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final totalPrimary = widget.points.fold<double>(
      0,
      (sum, item) => sum + item.primaryValue,
    );
    final avgPrimary = totalPrimary / widget.points.length;
    final isSinglePoint = widget.points.length == 1;
    final hasSecondary = widget.points.any((p) => p.secondaryValue > 0);
    final hasTertiary = widget.points.any((p) => p.tertiaryValue > 0);

    final chartKey = ValueKey(
      'analytics_spline_${widget.points.first.periodKey}_${widget.points.last.periodKey}_${widget.points.length}',
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 250.h,
          child: SfCartesianChart(
            key: chartKey,
            trackballBehavior: trackballBehavior,
            enableAxisAnimation: true,
            plotAreaBorderWidth: 0,
            margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 6.h),
            legend: Legend(
              isVisible: true,
              position: LegendPosition.top,
              alignment: ChartAlignment.center,
              overflowMode: LegendItemOverflowMode.wrap,
              toggleSeriesVisibility: true,
              textStyle: TextStyle(
                fontSize: 10.5.sp,
                fontWeight: FontWeight.w600,
                color: colors.onSurfaceVariant,
              ),
              itemPadding: 8.w,
            ),
            primaryXAxis: CategoryAxis(
              majorGridLines: const MajorGridLines(width: 0),
              axisLine: AxisLine(
                color: colors.outlineVariant.withValues(alpha: 0.3),
              ),
              labelStyle: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w600,
                color: colors.onSurfaceVariant,
              ),
              labelPlacement: LabelPlacement.onTicks,
            ),
            primaryYAxis: NumericAxis(
              axisLine: const AxisLine(width: 0),
              majorTickLines: const MajorTickLines(size: 0),
              majorGridLines: MajorGridLines(
                width: 0.8,
                color: colors.outlineVariant.withValues(alpha: 0.25),
                dashArray: const <double>[5, 5],
              ),
              labelFormat: '{value}',
              axisLabelFormatter: _formatCompactAxisLabel,
              plotBands: avgPrimary > 0
                  ? [
                      PlotBand(
                        start: avgPrimary,
                        end: avgPrimary,
                        borderColor: colors.primary.withValues(alpha: 0.45),
                        borderWidth: 1.2,
                        dashArray: const <double>[6, 6],
                        text:
                            'متوسط: ${AmountFormatter.formatValue(avgPrimary, decimalPlaces: 0)}',
                        textStyle: TextStyle(
                          fontSize: 8.5.sp,
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                        horizontalTextAlignment: TextAnchor.start,
                      ),
                    ]
                  : const [],
            ),
            series: isSinglePoint
                ? _buildSinglePointSeries(
                    colors.info,
                    colors.success,
                    colors.warning,
                    hasSecondary,
                    hasTertiary,
                  )
                : _buildSplineSeries(
                    colors.info,
                    colors.success,
                    colors.warning,
                    hasSecondary,
                    hasTertiary,
                  ),
          ),
        ),
        AppSpacing.vSm,
        _PeriodSelectorStrip(
          points: widget.points,
          selectedIndexNotifier: _selectedIndexNotifier,
          onSelect: (index) {
            _selectedIndexNotifier.value = index;
            trackballBehavior.showByIndex(index);
          },
        ),
      ],
    );
  }

  List<CartesianSeries<AnalyticsSeriesPoint, String>> _buildSinglePointSeries(
    Color primaryColor,
    Color secondaryColor,
    Color tertiaryColor,
    bool hasSecondary,
    bool hasTertiary,
  ) {
    return <CartesianSeries<AnalyticsSeriesPoint, String>>[
      ColumnSeries<AnalyticsSeriesPoint, String>(
        name: widget.config.primarySeriesLabel,
        dataSource: widget.points,
        xValueMapper: (p, _) => p.label,
        yValueMapper: (p, _) => p.primaryValue,
        onPointTap: _handlePointTap,
        borderRadius: BorderRadius.vertical(top: Radius.circular(6.r)),
        color: primaryColor,
        width: 0.28,
      ),
      if (hasSecondary)
        ColumnSeries<AnalyticsSeriesPoint, String>(
          name: widget.config.secondarySeriesLabel,
          dataSource: widget.points,
          xValueMapper: (p, _) => p.label,
          yValueMapper: (p, _) => p.secondaryValue,
          onPointTap: _handlePointTap,
          borderRadius: BorderRadius.vertical(top: Radius.circular(6.r)),
          color: secondaryColor,
          width: 0.28,
        ),
      if (hasTertiary)
        ColumnSeries<AnalyticsSeriesPoint, String>(
          name: widget.config.tertiarySeriesLabel,
          dataSource: widget.points,
          xValueMapper: (p, _) => p.label,
          yValueMapper: (p, _) => p.tertiaryValue,
          onPointTap: _handlePointTap,
          borderRadius: BorderRadius.vertical(top: Radius.circular(6.r)),
          color: tertiaryColor,
          width: 0.28,
        ),
    ];
  }

  List<CartesianSeries<AnalyticsSeriesPoint, String>> _buildSplineSeries(
    Color primaryColor,
    Color secondaryColor,
    Color tertiaryColor,
    bool hasSecondary,
    bool hasTertiary,
  ) {
    return <CartesianSeries<AnalyticsSeriesPoint, String>>[
      SplineAreaSeries<AnalyticsSeriesPoint, String>(
        name: widget.config.primarySeriesLabel,
        dataSource: widget.points,
        xValueMapper: (p, _) => p.label,
        yValueMapper: (p, _) => p.primaryValue,
        onPointTap: _handlePointTap,
        borderColor: primaryColor,
        borderWidth: 2.6,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            primaryColor.withValues(alpha: 0.34),
            primaryColor.withValues(alpha: 0.02),
          ],
        ),
        markerSettings: MarkerSettings(
          isVisible: true,
          width: 6,
          height: 6,
          borderWidth: 1.5,
          borderColor: primaryColor,
        ),
      ),
      if (hasSecondary)
        SplineAreaSeries<AnalyticsSeriesPoint, String>(
          name: widget.config.secondarySeriesLabel,
          dataSource: widget.points,
          xValueMapper: (p, _) => p.label,
          yValueMapper: (p, _) => p.secondaryValue,
          onPointTap: _handlePointTap,
          borderColor: secondaryColor,
          borderWidth: 2.2,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              secondaryColor.withValues(alpha: 0.22),
              secondaryColor.withValues(alpha: 0.01),
            ],
          ),
        ),
      if (hasTertiary)
        SplineSeries<AnalyticsSeriesPoint, String>(
          name: widget.config.tertiarySeriesLabel,
          dataSource: widget.points,
          xValueMapper: (p, _) => p.label,
          yValueMapper: (p, _) => p.tertiaryValue,
          onPointTap: _handlePointTap,
          color: tertiaryColor,
          width: 2.0,
          dashArray: const <double>[5, 4],
        ),
    ];
  }
}

class _TooltipCard extends StatelessWidget {
  const _TooltipCard({required this.point, required this.config});

  final AnalyticsSeriesPoint point;
  final AnalyticsHubConfig config;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final marginPct = point.primaryValue > 0
        ? ((point.netValue / point.primaryValue) * 100).toStringAsFixed(1)
        : '0.0';
    final isPositive = point.netValue >= 0;
    final deltaColor = isPositive ? colors.success : colors.error;

    return Container(
      constraints: BoxConstraints(minWidth: 168.w, maxWidth: 225.w),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: colors.inverseSurface.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.8),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                      color: colors.onInverseSurface.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Icon(
                      Icons.calendar_month_rounded,
                      size: 11.sp,
                      color: colors.info,
                    ),
                  ),
                  SizedBox(width: 5.w),
                  Text(
                    point.label,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: colors.onInverseSurface,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
                decoration: BoxDecoration(
                  color: deltaColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  '${isPositive ? '+' : ''}$marginPct%',
                  style: TextStyle(
                    fontSize: 8.5.sp,
                    fontWeight: FontWeight.w800,
                    color: deltaColor,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 4.h),
            child: Divider(
              height: 1,
              thickness: 0.8,
              color: colors.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          _TooltipRow(
            title: config.primarySeriesLabel,
            value: point.primaryValue,
            unit: config.unitLabel,
            color: colors.info,
          ),
          if (point.secondaryValue > 0)
            _TooltipRow(
              title: config.secondarySeriesLabel,
              value: point.secondaryValue,
              unit: config.unitLabel,
              color: colors.success,
            ),
          if (point.tertiaryValue > 0)
            _TooltipRow(
              title: config.tertiarySeriesLabel,
              value: point.tertiaryValue,
              unit: config.unitLabel,
              color: colors.warning,
            ),
          _TooltipRow(
            title: config.netSeriesLabel,
            value: point.netValue,
            unit: config.unitLabel,
            color: deltaColor,
          ),
        ],
      ),
    );
  }
}

class _TooltipRow extends StatelessWidget {
  const _TooltipRow({
    required this.title,
    required this.value,
    required this.unit,
    required this.color,
  });

  final String title;
  final double value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6.w,
                height: 6.w,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: colors.onInverseSurface.withValues(alpha: 0.72),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AmountFormatter.formatValue(value, decimalPlaces: 0),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: colors.onInverseSurface,
                ),
              ),
              SizedBox(width: 3.w),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 8.5.sp,
                  color: colors.onInverseSurface.withValues(alpha: 0.62),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PeriodSelectorStrip extends StatelessWidget {
  const _PeriodSelectorStrip({
    required this.points,
    required this.selectedIndexNotifier,
    required this.onSelect,
  });

  final List<AnalyticsSeriesPoint> points;
  final ValueNotifier<int> selectedIndexNotifier;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ValueListenableBuilder<int>(
      valueListenable: selectedIndexNotifier,
      builder: (context, selectedIndex, _) {
        return SizedBox(
          height: 32.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: points.length,
            separatorBuilder: (_, _) => SizedBox(width: 6.w),
            itemBuilder: (_, index) {
              final isSelected = index == selectedIndex;
              return InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelect(index);
                },
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colors.primary.withValues(alpha: 0.14)
                        : colors.surfaceContainerHighest.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: isSelected
                          ? colors.primary
                          : colors.outlineVariant.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    points[index].label,
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
