import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/cards/models/executive_card_metric_data.dart';

/// A responsive strip for any small set of labeled values.
class ExecutiveMetricsStrip extends StatelessWidget {
  const ExecutiveMetricsStrip({
    super.key,
    required this.metrics,
    this.padding,
    this.compactBreakpoint = 310,
  });

  final List<ExecutiveCardMetricData> metrics;
  final EdgeInsetsGeometry? padding;
  final double compactBreakpoint;

  @override
  Widget build(BuildContext context) {
    if (metrics.isEmpty) return const SizedBox.shrink();

    final colors = context.colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final useGrid = metrics.length > 3 ||
            constraints.maxWidth < compactBreakpoint;
        final entries = metrics.map((metric) {
          return _ExecutiveMetricEntry(metric: metric);
        }).toList(growable: false);

        return Container(
          padding: padding ??
              EdgeInsets.symmetric(horizontal: 10.r, vertical: 10.r),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow.withValues(alpha: .35),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: .4),
            ),
          ),
          child: useGrid
              ? Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (var index = 0; index < entries.length; index++)
                      SizedBox(
                        width: (constraints.maxWidth -
                                (padding == null ? 20.r : 0) -
                                AppSpacing.sm) /
                            2,
                        child: entries[index],
                      ),
                  ],
                )
              : Row(
                  children: [
                    for (var index = 0; index < entries.length; index++) ...[
                      if (index > 0)
                        Container(
                          width: 1,
                          height: 28.r,
                          margin: EdgeInsets.symmetric(horizontal: 6.r),
                          color: colors.outlineVariant.withValues(alpha: .5),
                        ),
                      Expanded(
                        flex: metrics[index].flex,
                        child: entries[index],
                      ),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

class _ExecutiveMetricEntry extends StatelessWidget {
  const _ExecutiveMetricEntry({required this.metric});

  final ExecutiveCardMetricData metric;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          metric.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.labelSmall.copyWith(
            color: colors.onSurfaceVariant,
            fontSize: 10.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 3.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            metric.value,
            maxLines: 1,
            style: metric.isEmphasized
                ? AppTypography.titleMedium.copyWith(
                    color: metric.textColor ?? colors.primary,
                    fontWeight: FontWeight.w900,
                  )
                : AppTypography.labelLarge.copyWith(
                    color: metric.textColor ?? colors.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
          ),
        ),
      ],
    );
  }
}
