import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_motion.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/widgets/charts/analytics_hub/analytics_hub_color_resolver.dart';
import 'package:netsales/widgets/charts/analytics_hub/analytics_hub_models.dart';
import 'package:netsales/widgets/feedback/custom_skeleton_shimmer.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

/// مخطط رادار الهيكل المالي (Donut Hub Chart) مع مركز تفاعلي حي (Center HUD)
/// وأسطورة قابلة للنقر بأسلوب قيد المعتمد.
class CustomAnalyticsDonutChart extends StatefulWidget {
  const CustomAnalyticsDonutChart({
    super.key,
    required this.slices,
    required this.centerMetricRatio,
    this.config = const AnalyticsHubConfig(),
    this.isLoading = false,
  });

  final List<AnalyticsDistributionSlice> slices;

  /// النسبة المئوية المعروضة في المركز عند عدم تحديد شريحة (مثل نسبة التحصيل أو هامش التدفق).
  final double centerMetricRatio;
  final AnalyticsHubConfig config;
  final bool isLoading;

  @override
  State<CustomAnalyticsDonutChart> createState() =>
      _CustomAnalyticsDonutChartState();
}

class _CustomAnalyticsDonutChartState extends State<CustomAnalyticsDonutChart> {
  int _selectedIndex = -1;

  @override
  void didUpdateWidget(covariant CustomAnalyticsDonutChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedIndex >= widget.slices.length) {
      _selectedIndex = -1;
    }
  }

  void _toggleSelection(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedIndex = _selectedIndex == index ? -1 : index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (widget.isLoading) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 220.h,
            child: Center(
              child: CustomSkeletonShimmer(
                child: Container(
                  width: 155.w,
                  height: 155.w,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          AppSpacing.vSm,
          CustomSkeletonShimmer(
            child: Container(
              height: 44.h,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
        ],
      );
    }

    final validSlices =
        widget.slices.where((s) => s.amount > 0).toList(growable: false);

    if (validSlices.isEmpty) {
      return Container(
        constraints: BoxConstraints(minHeight: 190.h),
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(vertical: 20.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.pie_chart_outline_rounded,
              size: 36.sp,
              color: colors.outline,
            ),
            AppSpacing.vSm,
            Text(
              widget.config.donutEmptyMessage,
              style: TextStyle(
                fontSize: 12.sp,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    final grandTotal = validSlices.fold<double>(0, (sum, s) => sum + s.amount);
    final hasSelection =
        _selectedIndex >= 0 && _selectedIndex < validSlices.length;
    final selectedSlice = hasSelection ? validSlices[_selectedIndex] : null;
    final selectedColor = selectedSlice == null
        ? null
        : AnalyticsHubColorResolver.resolve(
            colors: colors,
            role: selectedSlice.colorRole,
            override: selectedSlice.color,
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 215.h,
          child: SfCircularChart(
            key: ValueKey('analytics_donut_${validSlices.length}'),
            margin: EdgeInsets.zero,
            annotations: <CircularChartAnnotation>[
              CircularChartAnnotation(
                widget: _CenterHud(
                  grandTotal: grandTotal,
                  centerMetricRatio: widget.centerMetricRatio,
                  selectedSlice: selectedSlice,
                  config: widget.config,
                ),
              ),
            ],
            series: <CircularSeries<AnalyticsDistributionSlice, String>>[
              DoughnutSeries<AnalyticsDistributionSlice, String>(
                dataSource: validSlices,
                xValueMapper: (d, _) => d.label,
                yValueMapper: (d, _) => d.amount,
                pointColorMapper: (d, _) => AnalyticsHubColorResolver.resolve(
                  colors: colors,
                  role: d.colorRole,
                  override: d.color,
                ),
                innerRadius: '68%',
                radius: '90%',
                explode: true,
                explodeIndex: _selectedIndex,
                explodeOffset: '8%',
                animationDuration: 750,
                strokeColor: colors.surface,
                strokeWidth: 2,
                onPointTap: (details) =>
                    _toggleSelection(details.pointIndex ?? -1),
              ),
            ],
          ),
        ),
        AppSpacing.vSm,
        _LegendGrid(
          slices: validSlices,
          grandTotal: grandTotal,
          selectedIndex: _selectedIndex,
          unitLabel: widget.config.unitLabel,
          onTapSlice: _toggleSelection,
        ),
      ],
    );
  }
}

class _CenterHud extends StatelessWidget {
  const _CenterHud({
    required this.grandTotal,
    required this.centerMetricRatio,
    required this.selectedSlice,
    required this.config,
  });

  final double grandTotal;
  final double centerMetricRatio;
  final AnalyticsDistributionSlice? selectedSlice;
  final AnalyticsHubConfig config;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selectedColor = selectedSlice == null
        ? null
        : AnalyticsHubColorResolver.resolve(
            colors: colors,
            role: selectedSlice!.colorRole,
            override: selectedSlice!.color,
          );
    final isPositive = centerMetricRatio >= 0;
    final ratioColor = isPositive ? colors.success : colors.error;

    return AnimatedSwitcher(
      duration: AppMotion.duration(context, AppMotion.fast),
      child: selectedSlice != null
          ? KeyedSubtree(
              key: ValueKey('hud_slice_${selectedSlice!.id}'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 2.h,
                    ),
                    decoration: BoxDecoration(
                      color: selectedColor!.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          selectedSlice!.icon,
                          size: 10.sp,
                          color: selectedColor!,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          selectedSlice!.label,
                          style: TextStyle(
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.bold,
                            color: selectedColor!,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    '${AmountFormatter.formatValue(selectedSlice!.amount, decimalPlaces: 0)} ${config.unitLabel}',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w900,
                      color: colors.onSurface,
                    ),
                  ),
                  Text(
                    '${grandTotal > 0 ? ((selectedSlice!.amount / grandTotal) * 100).toStringAsFixed(1) : '0.0'}% من الهيكل',
                    style: TextStyle(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w700,
                      color: selectedColor!,
                    ),
                  ),
                ],
              ),
            )
          : KeyedSubtree(
              key: const ValueKey('hud_overview'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    config.donutCenterPrimaryLabel,
                    style: TextStyle(
                      fontSize: 9.5.sp,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    '${centerMetricRatio.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w900,
                      color: ratioColor,
                    ),
                  ),
                  Text(
                    'انقر شريحة للتفصيل',
                    style: TextStyle(
                      fontSize: 8.5.sp,
                      color: colors.outline,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _LegendGrid extends StatelessWidget {
  const _LegendGrid({
    required this.slices,
    required this.grandTotal,
    required this.selectedIndex,
    required this.unitLabel,
    required this.onTapSlice,
  });

  final List<AnalyticsDistributionSlice> slices;
  final double grandTotal;
  final int selectedIndex;
  final String unitLabel;
  final ValueChanged<int> onTapSlice;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedColors = slices
        .map(
          (slice) => AnalyticsHubColorResolver.resolve(
            colors: colors,
            role: slice.colorRole,
            override: slice.color,
          ),
        )
        .toList(growable: false);

    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        for (int i = 0; i < slices.length; i++)
          InkWell(
            onTap: () => onTapSlice(i),
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: AnimatedContainer(
              duration: AppMotion.duration(context, AppMotion.fast),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
              decoration: BoxDecoration(
                color: selectedIndex == i
                    ? resolvedColors[i].withValues(alpha: 0.12)
                    : colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: selectedIndex == i
                      ? resolvedColors[i]
                      : colors.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: BoxDecoration(
                      color: resolvedColors[i],
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    slices[i].label,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    '${AmountFormatter.formatValue(slices[i].amount, decimalPlaces: 0)} $unitLabel',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    '(${grandTotal > 0 ? ((slices[i].amount / grandTotal) * 100).toStringAsFixed(0) : 0}%)',
                    style: TextStyle(
                      fontSize: 9.5.sp,
                      fontWeight: FontWeight.w700,
                      color: resolvedColors[i],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
