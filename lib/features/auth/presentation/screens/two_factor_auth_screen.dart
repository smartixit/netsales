import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_breakpoints.dart';
import 'package:netsales/features/auth/presentation/controllers/two_factor_auth_controller.dart';
import 'package:netsales/features/auth/presentation/widgets/otp/two_factor_device_card.dart';
import 'package:netsales/core/utils/form_validators.dart';
import 'package:netsales/widgets/forms/otp_verification_form_card.dart';
import 'package:netsales/widgets/forms/otp_verification_header.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';

/// واجهة التحقق بخطوتين وتأكيد الجهاز (TwoFactorAuthScreen)
///
/// مبنية وفق نمط المعمارية المعيارية الموحدة (Modular Composite View)؛ خالية تماماً
/// من دوال `_build...()` المساعدة، وتعتمد على [CustomAppScaffold] الموحد لتوفير التدرج السيادي والمظهر الزجاجي الانسيابي.
class TwoFactorAuthScreen extends GetView<TwoFactorAuthController> {
  const TwoFactorAuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomAppScaffold(
      useSurfaceMesh: true,
      showBackButton: true,
      onBackPressed: controller.cancelAndGoBack,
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
              title: 'التحقق بخطوتين (2FA)',
              description: 'تم إرسال رمز الأمان المكون من 6 أرقام إلى',
              maskedPhone: controller.maskedPhone,
            ),

            AppSpacing.vLg,

            TwoFactorDeviceCard(
              displayDeviceName: controller.displayDeviceName,
            ),

            AppSpacing.vLg,

            Obx(
              () => OtpVerificationFormCard(
                formKey: controller.formKey,
                otpController: controller.otpController,
                validator: (value) => FormValidators.otpValidator(
                  fieldName: 'رمز الأمان',
                  length: 6,
                )(value),
                onCompleted: (pin) => controller.submitOtp(pin),
                onSubmit: () => controller.submitOtp(),
                onResend: controller.resendOtp,
                canResend: controller.canResend.value,
                cooldownLabel: 'إعادة إرسال الرمز بعد ${controller.cooldownSeconds.value} ثانية',
                resendLabel: 'إعادة إرسال رمز الأمان',
                isResending: controller.isResending.value,
                submitLabel: 'تأكيد الجهاز والدخول',
                submitIcon: Icons.lock_open_rounded,
                isLoading: controller.isLoading.value,
                onCancel: controller.cancelAndGoBack,
                cancelLabel: 'إلغاء والعودة لتسجيل الدخول',
              ),
            ),

            AppSpacing.vLg,
          ],
        ),
      ),
    );
  }
}
