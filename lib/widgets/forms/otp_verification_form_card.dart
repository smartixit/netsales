import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_motion.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/inputs/custom_pin_field.dart';

/// Shared OTP form presentation. Controllers and use cases remain flow-specific.
class OtpVerificationFormCard extends StatelessWidget {
  const OtpVerificationFormCard({
    super.key,
    required this.formKey,
    required this.otpController,
    required this.validator,
    required this.onCompleted,
    required this.onSubmit,
    required this.onResend,
    required this.canResend,
    required this.cooldownLabel,
    required this.resendLabel,
    required this.isResending,
    required this.submitLabel,
    required this.submitIcon,
    required this.isLoading,
    this.onCancel,
    this.cancelLabel,
    this.cancelIcon = Icons.arrow_back_rounded,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController otpController;
  final FormFieldValidator<String> validator;
  final ValueChanged<String> onCompleted;
  final VoidCallback onSubmit;
  final VoidCallback onResend;
  final bool canResend;
  final String cooldownLabel;
  final String resendLabel;
  final bool isResending;
  final String submitLabel;
  final IconData submitIcon;
  final bool isLoading;
  final VoidCallback? onCancel;
  final String? cancelLabel;
  final IconData cancelIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: CustomPinField(
                  length: 6,
                  controller: otpController,
                  autofocus: true,
                  useNativeKeyboard: true,
                  validator: validator,
                  onCompleted: (pin) {
                    if (formKey.currentState?.validate() ?? false) onCompleted(pin);
                  },
                ),
              ),
              AppSpacing.vLg,
              Center(
                child: canResend
                    ? CustomButton.text(
                        text: resendLabel,
                        icon: Icons.refresh_rounded,
                        loading: isResending,
                        onPressed: onResend,
                      )
                    : Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.timer_outlined, size: 15.r, color: colors.onSurfaceVariant),
                            AppSpacing.hXxs,
                            Text(
                              cooldownLabel,
                              style: AppTypography.labelMedium.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              AppSpacing.vXxl,
              CustomButton.primary(
                text: submitLabel,
                icon: submitIcon,
                size: AppButtonSize.large,
                height: 52.h,
                loading: isLoading,
                onPressed: () {
                  if (formKey.currentState?.validate() ?? false) onSubmit();
                },
              ),
              if (onCancel != null && cancelLabel != null) ...[
                AppSpacing.vMd,
                Center(
                  child: CustomButton.text(
                    text: cancelLabel!,
                    icon: cancelIcon,
                    onPressed: onCancel,
                  ),
                ),
              ],
            ],
          ),
        )
        .animate()
        .fadeIn(duration: AppMotion.normal)
        .slideY(begin: 0.1, end: 0, duration: AppMotion.normal, curve: AppMotion.emphasized);
  }
}
