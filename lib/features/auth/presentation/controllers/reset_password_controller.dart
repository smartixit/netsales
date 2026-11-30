import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/session_service.dart';
import 'package:netsales/features/auth/domain/usecases/reset_password_use_case.dart';
import 'package:netsales/features/auth/domain/usecases/update_password_use_case.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// متحكم شاشة تعيين/تغيير وإعادة تعيين كلمة المرور (ResetPasswordController)
///
/// يدعم وضعين تشغيليين:
/// 1. وضع إعادة التعيين المباشر عبر رمز OTP (Direct Reset): عند استعادة كلمة المرور بدون جلسة سابقة.
/// 2. وضع التغيير المسجل أو الإلزامي (In-App / Forced Change): عند وجود جلسة نشطة أو كلمة مرور مؤقتة.
class ResetPasswordController extends GetxController {
  ResetPasswordController({
    required this.updatePasswordUseCase,
    required this.resetPasswordUseCase,
  });

  final UpdatePasswordUseCase updatePasswordUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController currentPasswordController =
      TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final RxBool isCurrentPasswordVisible = false.obs;
  final RxBool isNewPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;
  final RxBool isLoading = false.obs;

  /// هل إعادة التعيين مباشرة عبر رمز OTP واستعادة كلمة المرور؟
  late final bool isDirectReset;

  /// كود التحقق OTP (في وضع إعادة التعيين المباشر)
  late final String? otp;

  /// هل هذا التغيير إلزامي (مثل الدخول بكلمة مرور مؤقتة عبر SMS)؟
  late final bool isForced;

  /// رقم هاتف المستخدم
  late final String? userPhone;

  // مؤشرات معايير قوة كلمة المرور اللحظية (NIST Standards)
  final RxBool hasMinLength = false.obs;
  final RxBool hasUppercase = false.obs;
  final RxBool hasLowercase = false.obs;
  final RxBool hasDigit = false.obs;
  final RxBool hasSpecialChar = false.obs;
  final RxDouble passwordScore = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      otp = args['otp']?.toString();
      isDirectReset = otp != null && otp!.isNotEmpty;
      isForced = !isDirectReset && args['is_forced'] == true;
      userPhone = args['phone']?.toString();
      final prefillCurrent = args['current_password']?.toString();
      if (prefillCurrent != null && prefillCurrent.isNotEmpty) {
        currentPasswordController.text = prefillCurrent;
      }
    } else {
      otp = null;
      isDirectReset = false;
      isForced = SessionService.to.mustChangePassword;
      userPhone = SessionService.to.currentUser?.userPhoneNumber;
    }

    newPasswordController.addListener(_evaluatePasswordStrength);
  }

  /// تحليل قوة كلمة المرور لحظياً
  void _evaluatePasswordStrength() {
    final text = newPasswordController.text;
    hasMinLength.value = text.length >= 8;
    hasUppercase.value = text.contains(RegExp(r'[A-Z]'));
    hasLowercase.value = text.contains(RegExp(r'[a-z]'));
    hasDigit.value = text.contains(RegExp(r'[0-9]'));
    hasSpecialChar.value = text.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    int points = 0;
    if (hasMinLength.value) points++;
    if (hasUppercase.value) points++;
    if (hasLowercase.value) points++;
    if (hasDigit.value) points++;
    if (hasSpecialChar.value) points++;

    passwordScore.value = points / 5.0;
  }

  void toggleCurrentPasswordVisibility() => isCurrentPasswordVisible.toggle();

  void toggleNewPasswordVisibility() => isNewPasswordVisible.toggle();

  void toggleConfirmPasswordVisibility() => isConfirmPasswordVisible.toggle();

  /// إرسال طلب تعيين كلمة المرور الجديدة
  Future<void> submit() async {
    if (isLoading.value || isClosed) return;
    final form = formKey.currentState;
    if (form == null || !form.validate()) return;

    final newPass = newPasswordController.text;
    final confirmPass = confirmPasswordController.text;
    if (newPass != confirmPass) {
      CustomSnackbar.show(
        title: 'عدم تطابق',
        message: 'كلمة المرور وتأكيدها غير متطابقين.',
        type: SnackType.warning,
      );
      return;
    }
    if (!isDirectReset && currentPasswordController.text == newPass) {
      CustomSnackbar.show(
        title: 'كلمة المرور غير مقبولة',
        message:
            'يجب أن تكون كلمة المرور الجديدة مختلفة عن كلمة المرور الحالية.',
        type: SnackType.warning,
      );
      return;
    }

    var updated = false;
    final directReset = isDirectReset;
    isLoading.value = true;
    try {
      try {
        await CustomAnimationOverlay.showLoading(
          message: 'جاري تعيين كلمة المرور الجديدة...',
        );
        if (directReset) {
          if (userPhone == null || otp == null) {
            throw AppException('بيانات الاستعادة أو رمز التحقق غير مكتملة.');
          }
          await resetPasswordUseCase.execute(
            ResetPasswordParams(
              phoneNumber: userPhone!,
              otp: otp!,
              newPassword: newPass,
              confirmPassword: confirmPass,
            ),
          );
        } else {
          await updatePasswordUseCase.execute(
            UpdatePasswordParams(
              currentPassword: currentPasswordController.text,
              newPassword: newPass,
              confirmPassword: confirmPass,
            ),
          );
        }
        updated = true;
      } on AppException catch (error) {
        if (!isClosed) {
          CustomSnackbar.show(
            title: 'تعذر تعيين كلمة المرور',
            message: error.message,
            type: SnackType.error,
          );
        }
      } catch (error) {
        if (!isClosed) {
          CustomSnackbar.show(
            title: 'تعذر تعيين كلمة المرور',
            message: AppException.sanitizeMessage(error),
            type: SnackType.error,
          );
        }
      } finally {
        if (CustomAnimationOverlay.isShowing) {
          await CustomAnimationOverlay.hide();
        }
      }

      if (!updated || isClosed) return;
      try {
        await CustomAnimationOverlay.showSuccess(
          message: directReset
              ? 'تم إعادة تعيين كلمة المرور بنجاح! يمكنك الآن تسجيل الدخول بكلمة المرور الجديدة.'
              : 'تم تعيين كلمة المرور الجديدة بنجاح! مرحباً بك في النظام.',
        );
      } catch (_) {
        CustomSnackbar.show(
          title: 'تم تحديث كلمة المرور',
          message: 'تم حفظ كلمة المرور الجديدة بنجاح.',
          type: SnackType.info,
        );
      }

      if (isClosed) return;
      try {
        if (directReset) {
          await Get.offAllNamed<void>(
            AppRoutes.login,
            arguments: {'phone': userPhone},
          );
        } else {
          await Get.offAllNamed<void>(AppRoutes.dashboard);
        }
      } catch (_) {
        CustomSnackbar.show(
          title: 'تم تحديث كلمة المرور',
          message: 'تعذر الانتقال تلقائياً إلى الشاشة التالية.',
          type: SnackType.warning,
        );
      }
    } finally {
      if (!isClosed) isLoading.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }
  }

  Future<void> abortOrLogout() async {
    if (isDirectReset) {
      Get.back<void>();
    } else if (isForced) {
      // إذا كان التغيير إجبارياً، الخروج يلغي الجلسة المؤقتة ويعيد المستخدم لشاشة الدخول
      await SessionService.to.terminateSession();
      // قد تُزال الشاشة أثناء إنهاء الجلسة، فلا يجوز التنقّل بعد ذلك.
      if (isClosed) return;
      await Get.offAllNamed<void>(AppRoutes.login);
    } else {
      Get.back<void>();
    }
  }

  @override
  void onClose() {
    newPasswordController.removeListener(_evaluatePasswordStrength);
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
