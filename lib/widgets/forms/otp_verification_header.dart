import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_motion.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';

/// Shared OTP header presentation, independent from any verification use case.
class OtpVerificationHeader extends StatelessWidget {
  const OtpVerificationHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.maskedPhone,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String maskedPhone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
              width: 56.r,
              height: 56.r,
              decoration: BoxDecoration(
                color: colors.primaryContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: colors.primary.withValues(alpha: 0.15)),
              ),
              child: Icon(icon, color: colors.primary, size: 28.r),
            )
            .animate()
            .scale(
              begin: const Offset(0.9, 0.9),
              end: const Offset(1, 1),
              duration: AppMotion.normal,
              curve: AppMotion.springy,
            )
            .fadeIn(duration: AppMotion.normal),
        AppSpacing.vMd,
        Text(
              title,
              style: AppTypography.headlineMedium.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            )
            .animate()
            .fadeIn(duration: AppMotion.normal)
            .slideY(begin: 0.15, end: 0, duration: AppMotion.normal, curve: AppMotion.emphasized),
        AppSpacing.vXs,
        Text(
              description,
              style: AppTypography.bodyMedium.copyWith(color: colors.onSurfaceVariant),
              textAlign: TextAlign.center,
            )
            .animate()
            .fadeIn(duration: AppMotion.normal)
            .slideY(begin: 0.15, end: 0, duration: AppMotion.normal, curve: AppMotion.emphasized),
        AppSpacing.vXxs,
        Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  maskedPhone,
                  textDirection: TextDirection.ltr,
                  style: AppTypography.titleSmall.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  AppSpacing.hXs,
                  CustomButton.text(text: actionLabel!, onPressed: onAction),
                ],
              ],
            )
            .animate()
            .fadeIn(duration: AppMotion.normal)
            .slideY(begin: 0.15, end: 0, duration: AppMotion.normal, curve: AppMotion.emphasized),
      ],
    );
  }
}
