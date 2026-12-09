import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_motion.dart';

/// Owns the single shimmer animation used by all loading compositions.
class CustomSkeletonShimmer extends StatelessWidget {
  const CustomSkeletonShimmer({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.period,
    this.direction,
    this.enabled = true,
  });

  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;
  final Duration? period;
  final ShimmerDirection? direction;
  final bool enabled;

  static bool isInScope(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShimmerScope>() != null;

  @override
  Widget build(BuildContext context) {
    if (!enabled || AppMotion.disabled(context) || isInScope(context)) {
      return child;
    }

    final colors = AppColors.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return _ShimmerScope(
      child: Shimmer.fromColors(
        baseColor: baseColor ?? colors.skeletonBase,
        highlightColor: highlightColor ?? colors.skeletonHighlight,
        period: period ?? AppMotion.shimmer,
        direction:
            direction ?? (isRtl ? ShimmerDirection.rtl : ShimmerDirection.ltr),
        child: child,
      ),
    );
  }
}

class _ShimmerScope extends InheritedWidget {
  const _ShimmerScope({required super.child});

  @override
  bool updateShouldNotify(_ShimmerScope oldWidget) => false;
}
