import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/widgets/images/custom_cached_image.dart';
import 'package:netsales/widgets/indicators/custom_pulsing_indicator.dart';
import 'package:netsales/widgets/interactions/custom_interactive_bounce.dart';

/// الأحجام القياسية لويدجيت الأفاتار والشعار الموحد
enum AvatarBadgeSize {
  xs(20, 8, 3),
  sm(36, 12, 5),
  md(52, 16, 6),
  lg(72, 22, 8);

  final double dimension;
  final double fontSize;
  final double pulseSize;

  const AvatarBadgeSize(this.dimension, this.fontSize, this.pulseSize);
}

/// ويدجيت عام موحد للأفاتار والشعار مع هالة متدرجة ومؤشر نبض حي (CustomAvatarBadge)
/// قابل للاستخدام في أي شاشة أو مشروع بدون أي ارتباط بنطاق عمل مساحات العمل
class CustomAvatarBadge extends StatelessWidget {
  final String? imageUrl;
  final String initials;
  final AvatarBadgeSize size;
  final double? customDimension;
  final bool hasPulse;
  final Color? pulseColor;
  final List<Color>? gradientColors;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;

  const CustomAvatarBadge({
    super.key,
    required this.initials,
    this.imageUrl,
    this.size = AvatarBadgeSize.md,
    this.customDimension,
    this.hasPulse = true,
    this.pulseColor,
    this.gradientColors,
    this.onTap,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final dim = (customDimension ?? size.dimension).r;
    final effectiveRadius = borderRadius ?? BorderRadius.circular(AppRadius.lg);
    const borderWidth = 1.8;

    // Resolve corner radii against the actual outer size before insetting.
    // Deflating the RRect keeps the inner contour geometrically aligned with
    // the outer frame, including asymmetric and elliptical corner radii.
    final outerRRect = effectiveRadius.toRRect(
      Offset.zero & Size(dim, dim),
    );
    final innerRRect = outerRRect.deflate(borderWidth);
    final innerRadius = BorderRadius.only(
      topLeft: innerRRect.tlRadius,
      topRight: innerRRect.trRadius,
      bottomLeft: innerRRect.blRadius,
      bottomRight: innerRRect.brRadius,
    );

    final effectiveGradients =
        gradientColors ?? [colors.primary, colors.secondary];

    Widget content = Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: dim,
          height: dim,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: effectiveRadius,
            gradient: LinearGradient(
              colors: effectiveGradients,
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            boxShadow: [
              BoxShadow(
                color: effectiveGradients.first.withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.all(borderWidth),
          child: ClipRRect(
            borderRadius: innerRadius,
            child: Container(
              decoration: BoxDecoration(color: colors.surface),
              alignment: Alignment.center,
              child: CustomCachedImage.avatar(
                url: imageUrl,
                fallbackText: initials,
              ),
            ),
          ),
        ),
        if (hasPulse)
          Positioned(
            bottom: -1,
            left: -1,
            child: CustomPulsingIndicator(
              color: pulseColor ?? colors.primary,
              size: size.pulseSize.r,
              enablePing: true,
            ),
          ),
      ],
    );

    if (onTap != null) {
      return CustomInteractiveBounce(onTap: onTap, child: content);
    }

    return content;
  }
}
