import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_motion.dart';

/// Standard geometry for every application skeleton placeholder.
enum CustomSkeletonShape { rounded, square, circle, pill }

/// The single application entry point for skeleton placeholders and grouped
/// skeleton layouts. Color, contrast, animation direction and motion are owned
/// here; call sites provide geometry only.
class CustomSkeleton extends StatelessWidget {
  const CustomSkeleton({
    super.key,
    this.width,
    required this.height,
    this.shape = CustomSkeletonShape.rounded,
    this.enabled = true,
  }) : child = null;

  const CustomSkeleton.circle({
    super.key,
    required double diameter,
    this.enabled = true,
  }) : width = diameter,
       height = diameter,
       shape = CustomSkeletonShape.circle,
       child = null;

  /// Animates a composition made from [CustomSkeleton] placeholders.
  ///
  /// Use this only inside shared skeleton renderers when several shapes should
  /// share one sweep. A normal feature call site should use the geometry
  /// constructor above and must not build or style placeholder containers.
  const CustomSkeleton.group({
    super.key,
    required Widget child,
    this.enabled = true,
  }) : width = null,
       height = null,
       shape = CustomSkeletonShape.rounded,
       child = child;

  final double? width;
  final double? height;
  final CustomSkeletonShape shape;
  final Widget? child;
  final bool enabled;

  static bool isInScope(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CustomSkeletonScope>() !=
      null;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final content = child ?? _buildPlaceholder(colors);

    if (!enabled || AppMotion.disabled(context) || isInScope(context)) {
      return content;
    }

    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return _CustomSkeletonScope(
      child: Shimmer.fromColors(
        baseColor: colors.skeletonBase,
        highlightColor: colors.skeletonHighlight,
        period: AppMotion.shimmer,
        direction: isRtl ? ShimmerDirection.rtl : ShimmerDirection.ltr,
        child: content,
      ),
    );
  }

  Widget _buildPlaceholder(AppColors colors) {
    final borderRadius = switch (shape) {
      CustomSkeletonShape.rounded => AppRadius.smRadius,
      CustomSkeletonShape.square => AppRadius.noneRadius,
      CustomSkeletonShape.circle ||
      CustomSkeletonShape.pill => AppRadius.fullRadius,
    };

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.skeletonBase,
          borderRadius: borderRadius,
        ),
      ),
    );
  }
}

/// Prevents nested placeholders from creating competing shimmer animations.
class _CustomSkeletonScope extends InheritedWidget {
  const _CustomSkeletonScope({required super.child});

  @override
  bool updateShouldNotify(_CustomSkeletonScope oldWidget) => false;
}
