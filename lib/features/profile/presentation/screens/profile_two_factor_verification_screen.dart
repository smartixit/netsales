import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_breakpoints.dart';
import 'package:netsales/features/profile/presentation/controllers/profile_2fa_controller.dart';
import 'package:netsales/widgets/forms/otp_verification_form_card.dart';
import 'package:netsales/widgets/forms/otp_verification_header.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';

/// Profile-owned 2FA activation route using the application's shared OTP UI.
class ProfileTwoFactorVerificationScreen extends GetView<Profile2faController> {
  const ProfileTwoFactorVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomAppScaffold(
      useSurfaceMesh: true,
      showBackButton: true,
      onBackPressed: () => Get.back<void>(),
      maxWidth: AppBreakpoints.maxFormWidth,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          context.responsive(mobile: AppSpacing.lg, tablet: AppSpacing.xl),
          AppSpacing.appBarHeight + AppSpacing.md,
          context.responsive(mobile: AppSpacing.lg, tablet: AppSpacing.xl),
          AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OtpVerificationHeader(
              icon: Icons.security_rounded,
              title: 'تفعيل التحقق بخطوتين',
              description: 'تم إرسال رمز التحقق المكوّن من 6 أرقام إلى',
              maskedPhone: controller.maskedPhone,
            ),
            AppSpacing.vXl,
            Obx(
              () => OtpVerificationFormCard(
                formKey: controller.enableFormKey,
                otpController: controller.otpController,
                validator: controller.otpValidator,
                onCompleted: (pin) => controller.enableTwoFactor(pin),
                onSubmit: () => controller.enableTwoFactor(),
                onResend: () => controller.requestOtpForEnable(),
                canResend: controller.canResend.value,
                cooldownLabel: 'إعادة إرسال الرمز بعد ${controller.cooldownSeconds.value} ثانية',
                resendLabel: 'إعادة إرسال رمز التحقق',
                isResending: controller.isRequestingOtp.value,
                submitLabel: 'تأكيد وتفعيل التحقق بخطوتين',
                submitIcon: Icons.verified_user_rounded,
                isLoading: controller.isEnabling.value,
                onCancel: () => Get.back<void>(),
                cancelLabel: 'إلغاء والعودة إلى الملف الشخصي',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
