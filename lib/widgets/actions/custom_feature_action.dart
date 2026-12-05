import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_elevation.dart';
import 'package:netsales/core/themes/app_feature_colors.dart';
import 'package:netsales/core/themes/app_motion.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/interactions/custom_interactive_bounce.dart';

enum _FeatureActionLayout { compact, grid, wide }

/// A reusable, theme-aware glass action that represents a feature or
/// destination. Its tint is selected deterministically from AppFeatureColors.
class CustomFeatureAction extends StatelessWidget {
  const CustomFeatureAction._({
    super.key,
    required this.title,
    required this.icon,
    required this.layout,
    this.onPressed,
    this.description,
    this.color,
    this.colorIndex = 0,
    this.badge,
    this.enabled = true,
    this.semanticLabel,
  });

  factory CustomFeatureAction.compact({
    Key? key,
    required String title,
    required IconData icon,
    VoidCallback? onPressed,
    String? description,
    AppFeatureColor? color,
    int colorIndex = 0,
    Widget? badge,
    bool enabled = true,
    String? semanticLabel,
  }) => CustomFeatureAction._(
    key: key,
    title: title,
    icon: icon,
    onPressed: onPressed,
    description: description,
    color: color,
    colorIndex: colorIndex,
    badge: badge,
    enabled: enabled,
    semanticLabel: semanticLabel,
    layout: _FeatureActionLayout.compact,
  );

  factory CustomFeatureAction.grid({
    Key? key,
    required String title,
    required IconData icon,
    VoidCallback? onPressed,
    String? description,
    AppFeatureColor? color,
    int colorIndex = 0,
    Widget? badge,
    bool enabled = true,
    String? semanticLabel,
  }) => CustomFeatureAction._(
    key: key,
    title: title,
    icon: icon,
    onPressed: onPressed,
    description: description,
    color: color,
    colorIndex: colorIndex,
    badge: badge,
    enabled: enabled,
    semanticLabel: semanticLabel,
    layout: _FeatureActionLayout.grid,
  );

  factory CustomFeatureAction.wide({
    Key? key,
    required String title,
    required IconData icon,
    VoidCallback? onPressed,
    String? description,
    AppFeatureColor? color,
    int colorIndex = 0,
    Widget? badge,
    bool enabled = true,
    String? semanticLabel,
  }) => CustomFeatureAction._(
    key: key,
    title: title,
    icon: icon,
    onPressed: onPressed,
    description: description,
    color: color,
    colorIndex: colorIndex,
    badge: badge,
    enabled: enabled,
    semanticLabel: semanticLabel,
    layout: _FeatureActionLayout.wide,
  );

  final String title;
  final IconData icon;
  final VoidCallback? onPressed;
  final String? description;
  final AppFeatureColor? color;
  final int colorIndex;
  final Widget? badge;
  final bool enabled;
  final String? semanticLabel;
  // ignore: library_private_types_in_public_api
  final _FeatureActionLayout layout;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.colors;
    final featureColor = color ?? AppFeatureColors.at(colorIndex);
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final iconBackground = featureColor.backgroundFor(brightness);
    final iconForeground = featureColor.foregroundFor(brightness);
    final isEnabled = enabled && onPressed != null;
    final isWide = layout == _FeatureActionLayout.wide;
    final isCompact = layout == _FeatureActionLayout.compact;
    final isGrid = layout == _FeatureActionLayout.grid;
    final iconSize = isCompact ? 20.r : (isGrid ? 18.r : 24.r);
    final iconBoxSize = isCompact ? 42.r : (isGrid ? 36.r : 52.r);
    final radius = AppRadius.lgRadius;

    // The surface is a translucent tint of the feature color, not an opaque
    // pastel fill. BackdropFilter below supplies the actual glass refraction.
    final surfaceTop = iconBackground.withValues(
      alpha: isDark ? 0.76 : 0.78,
    );
    final surfaceBottom = iconBackground.withValues(
      alpha: isDark ? 0.62 : 0.64,
    );
    final borderColor = isDark
        ? iconForeground.withValues(alpha: 0.34)
        : iconForeground.withValues(alpha: 0.22);

    final iconBox = SizedBox(
      width: iconBoxSize,
      height: iconBoxSize,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: iconBackground.withValues(alpha: isDark ? 0.72 : 0.82),
          borderRadius: AppRadius.mdRadius,
          border: Border.all(
            color: iconForeground.withValues(alpha: isDark ? 0.26 : 0.14),
          ),
        ),
        child: Center(
          child: Icon(icon, size: iconSize, color: iconForeground),
        ),
      ),
    );

    final titleWidget = Text(
      title,
      maxLines: isWide ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      textAlign: isWide ? TextAlign.start : TextAlign.center,
      style: (isGrid ? AppTypography.labelSmall : AppTypography.labelMedium)
          .copyWith(
            color: themeColors.onSurface,
            fontWeight: FontWeight.w700,
          ),
    );

    final descriptionWidget = description == null || description!.isEmpty
        ? null
        : Text(
            description!,
            maxLines: isWide ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            textAlign: isWide ? TextAlign.start : TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: themeColors.onSurfaceVariant,
            ),
          );

    final Widget content;
    if (isWide) {
      content = Row(
        children: [
          iconBox,
          AppSpacing.hMd,
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleWidget,
                if (descriptionWidget != null) ...[
                  AppSpacing.vXxs,
                  descriptionWidget,
                ],
              ],
            ),
          ),
          if (badge != null) ...[AppSpacing.hSm, badge!],
          Icon(
            Icons.chevron_left_rounded,
            size: 20.r,
            color: themeColors.onSurfaceVariant,
          ),
        ],
      );
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              iconBox,
              if (badge != null)
                PositionedDirectional(
                  top: -5.r,
                  end: -5.r,
                  child: badge!,
                ),
            ],
          ),
          if (isGrid) AppSpacing.vXxs else AppSpacing.vSm,
          titleWidget,
          if (descriptionWidget != null) ...[
            AppSpacing.vXxs,
            descriptionWidget,
          ],
        ],
      );
    }

    final surface = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
        child: Container(
          constraints: BoxConstraints(
            minHeight: isWide
                ? 76.h
                : (isCompact ? 96.h : (isGrid ? 88.h : 112.h)),
          ),
          padding: EdgeInsets.all(isGrid ? AppSpacing.xs : AppSpacing.sm),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [surfaceTop, surfaceBottom],
            ),
            borderRadius: radius,
            border: Border.all(color: borderColor, width: 1.0),
            boxShadow: [
              ...AppElevation.tinted(
                context,
                iconForeground,
                alpha: isDark ? 0.10 : 0.075,
                blur: 18,
                dy: 5,
              ),
              BoxShadow(
                color: Colors.white.withValues(alpha: isDark ? 0.035 : 0.62),
                blurRadius: 0,
                spreadRadius: 0,
                offset: const Offset(0, 0),
              ),
            ],
          ),
          child: Center(child: content),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: semanticLabel ?? title,
      child: Opacity(
        opacity: isEnabled ? 1 : 0.48,
        child: CustomInteractiveBounce(
          onTap: isEnabled ? onPressed : null,
          duration: AppMotion.fast,
          child: surface,
        ),
      ),
    );
  }
}
