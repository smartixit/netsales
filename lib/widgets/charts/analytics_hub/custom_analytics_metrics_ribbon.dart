import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/widgets/charts/analytics_hub/analytics_hub_color_resolver.dart';
import 'package:netsales/widgets/charts/analytics_hub/analytics_hub_models.dart';
import 'package:netsales/widgets/feedback/custom_skeleton_shimmer.dart';

/// شريط المؤشرات الإحصائية السريعة أعلى الرسم البياني بأسلوب قيد المعتمد.
class CustomAnalyticsMetricsRibbon extends StatelessWidget {
  const CustomAnalyticsMetricsRibbon({
    super.key,
    required this.metrics,
    this.isLoading = false,
  });

  final List<AnalyticsRibbonMetric> metrics;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (metrics.isEmpty && !isLoading) return const SizedBox.shrink();

    final count = isLoading && metrics.isEmpty ? 3 : metrics.length;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < count; i++) ...[
            if (i > 0) AppSpacing.hSm,
            Expanded(
              child: isLoading && metrics.isEmpty
                  ? CustomSkeletonShimmer(
                      child: Container(
                        height: 76.h,
                        decoration: BoxDecoration(
                          color: context.colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                      ),
                    )
                  : _MetricTile(metric: metrics[i], isLoading: isLoading),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.metric, required this.isLoading});

  final AnalyticsRibbonMetric metric;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accentColor = AnalyticsHubColorResolver.resolve(
      colors: colors,
      role: metric.colorRole,
      override: metric.accentColor,
    );

    if (isLoading) {
      return CustomSkeletonShimmer(
        child: Container(
          height: 76.h,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.22),
          width: 0.9,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(metric.icon, size: 13.sp, color: accentColor),
              SizedBox(width: 4.w),
              Expanded(
                child: Text(
                  metric.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5.sp,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              if (metric.badgeText != null)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    metric.badgeText!,
                    style: TextStyle(
                      fontSize: 8.sp,
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 4.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  metric.valueText,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w900,
                    color: colors.onSurface,
                  ),
                ),
                if (metric.unit != null) ...[
                  SizedBox(width: 3.w),
                  Text(
                    metric.unit!,
                    style: TextStyle(
                      fontSize: 8.5.sp,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            metric.subValueText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 8.5.sp,
              fontWeight: FontWeight.w600,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}
