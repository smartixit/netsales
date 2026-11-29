import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_breakpoints.dart';
import 'package:netsales/features/auth/presentation/controllers/verify_otp_controller.dart';
import 'package:netsales/core/utils/form_validators.dart';
import 'package:netsales/widgets/forms/otp_verification_form_card.dart';
import 'package:netsales/widgets/forms/otp_verification_header.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';

/// واجهة التحقق من رمز الاستعادة OTP المعتمدة على Pinput (VerifyOtpScreen)
///
/// مبنية وفق نمط الـ Modular Composite View؛ حيث لا تحتوي على أي دوال مساعدة `_build...()`،
/// وتعتمد على [CustomAppScaffold] الموحد لتوفير التدرج السيادي والمظهر الزجاجي الانسيابي الخالي من أي قطع حاد.
class VerifyOtpScreen extends GetView<VerifyOtpController> {
  const VerifyOtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomAppScaffold(
      useSurfaceMesh: true,
      showBackButton: true,
      onBackPressed: controller.goToChangePhone,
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
            // 1. قسم الترويسة ورقم الهاتف المقنع
            OtpVerificationHeader(
              icon: Icons.sms_rounded,
              title: 'رمز التحقق',
              description: 'تم إرسال رمز التحقق المكون من 6 أرقام إلى',
              maskedPhone: controller.maskedPhone,
              actionLabel: 'تغيير الرقم',
              onAction: controller.goToChangePhone,
            ),

            AppSpacing.vXl,

            Obx(
              () => OtpVerificationFormCard(
                formKey: controller.formKey,
                otpController: controller.otpController,
                validator: (value) => FormValidators.otpValidator(
                  fieldName: 'رمز التحقق',
                  length: 6,
                )(value),
                onCompleted: (pin) => controller.submitOtp(pin),
                onSubmit: () => controller.submitOtp(),
                onResend: controller.resendOtp,
                canResend: controller.canResend.value,
                cooldownLabel: 'إعادة إرسال الرمز بعد ${controller.cooldownSeconds.value} ثانية',
                resendLabel: 'إعادة إرسال رمز التحقق',
                isResending: controller.isResending.value,
                submitLabel: 'التحقق وتأكيد الاستعادة',
                submitIcon: Icons.check_circle_outline_rounded,
                isLoading: controller.isLoading.value,
              ),
            ),

            AppSpacing.vLg,
          ],
        ),
      ),
    );
  }
}
