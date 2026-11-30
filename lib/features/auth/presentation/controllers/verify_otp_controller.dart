import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/themes/app_motion.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/features/auth/domain/usecases/request_password_reset_use_case.dart';
import 'package:netsales/features/auth/domain/usecases/verify_reset_otp_use_case.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// متحكم شاشة التحقق من كود الاستعادة OTP (VerifyOtpController)
class VerifyOtpController extends GetxController {
  VerifyOtpController({
    required this.verifyResetOtpUseCase,
    required this.requestPasswordResetUseCase,
  });

  final VerifyResetOtpUseCase verifyResetOtpUseCase;
  final RequestPasswordResetUseCase requestPasswordResetUseCase;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController otpController = TextEditingController();

  late final String phone;
  final RxBool isLoading = false.obs;
  final RxBool isResending = false.obs;

  // مؤقت التهدئة لإعادة إرسال الرمز
  final RxInt cooldownSeconds = 60.obs;
  final RxBool canResend = false.obs;
  Timer? _cooldownTimer;

  /// تفعيل لوحة المفاتيح الرقمية المدمجة (افتراضياً مفعلة كالتطبيقات العالمية)
  final RxBool isCustomKeyboard = true.obs;

  /// تبديل نمط لوحة المفاتيح بين المدمجة وكيبورد النظام
  void toggleKeyboard() => isCustomKeyboard.toggle();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    phone = (args is Map ? args['phone']?.toString() : null) ?? '';
    _startCooldownTimer();
  }

  /// رقم الهاتف مقنعاً لحماية الخصوصية (مثال: 772***781)
  String get maskedPhone => TextFormatter.maskPhone(phone);

  void _startCooldownTimer() {
    canResend.value = false;
    cooldownSeconds.value = 60;
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(AppMotion.cooldownTick, (timer) {
      if (cooldownSeconds.value > 0) {
        cooldownSeconds.value--;
      } else {
        canResend.value = true;
        timer.cancel();
      }
    });
  }

  /// إعادة إرسال رمز التحقق
  Future<void> resendOtp() async {
    if (!canResend.value || isResending.value || isClosed) return;

    var sent = false;
    isResending.value = true;
    try {
      try {
        await CustomAnimationOverlay.showLoading(
          message: 'جارٍ إعادة إرسال رمز التحقق...',
        );
        await requestPasswordResetUseCase.execute(phone);
        _startCooldownTimer();
        sent = true;
      } on AppException catch (error) {
        if (!isClosed) {
          CustomSnackbar.show(
            title: 'تعذر إعادة الإرسال',
            message: error.message,
            type: SnackType.error,
          );
        }
      } catch (error) {
        if (!isClosed) {
          CustomSnackbar.show(
            title: 'تعذر إعادة الإرسال',
            message: AppException.sanitizeMessage(error),
            type: SnackType.error,
          );
        }
      } finally {
        if (CustomAnimationOverlay.isShowing) {
          await CustomAnimationOverlay.hide();
        }
      }

      if (!sent || isClosed) return;
      try {
        await CustomAnimationOverlay.showSuccess(
          message: 'تم إرسال رمز تحقق جديد إلى هاتفك.',
        );
      } catch (_) {
        CustomSnackbar.show(
          title: 'تم إرسال الرمز',
          message: 'تم الإرسال، لكن تعذر عرض حركة النجاح.',
          type: SnackType.info,
        );
      }
    } finally {
      if (!isClosed) isResending.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }
  }

  Future<void> submitOtp([String? pin]) async {
    if (isLoading.value || isClosed) return;
    if (pin != null && pin.isNotEmpty) otpController.text = pin;

    final form = formKey.currentState;
    if (form == null || !form.validate()) return;

    var verified = false;
    isLoading.value = true;
    try {
      try {
        await CustomAnimationOverlay.showLoading();
        await verifyResetOtpUseCase.execute(
          VerifyResetOtpParams(
            phoneNumber: phone,
            otp: otpController.text.trim(),
          ),
        );
        verified = true;
      } on AppException catch (error) {
        if (!isClosed) {
          otpController.clear();
          CustomSnackbar.show(
            title: 'رمز التحقق غير صحيح',
            message: error.message,
            type: SnackType.error,
          );
        }
      } catch (error) {
        if (!isClosed) {
          otpController.clear();
          CustomSnackbar.show(
            title: 'تعذر التحقق من الرمز',
            message: AppException.sanitizeMessage(error),
            type: SnackType.error,
          );
        }
      } finally {
        if (CustomAnimationOverlay.isShowing) {
          await CustomAnimationOverlay.hide();
        }
      }

      if (!verified || isClosed) return;
      try {
        await CustomAnimationOverlay.showSuccess(
          message:
              'تم التحقق بنجاح! تم إرسال كلمة المرور المؤقتة الجديدة إلى هاتفك عبر رسالة SMS.',
        );
      } catch (_) {
        CustomSnackbar.show(
          title: 'تم التحقق بنجاح',
          message: 'تم قبول الرمز. يمكنك المتابعة إلى تسجيل الدخول.',
          type: SnackType.info,
        );
      }

      if (isClosed) return;
      try {
        await Get.offAllNamed<void>(
          AppRoutes.login,
          arguments: {'phone': phone},
        );
      } catch (_) {
        CustomSnackbar.show(
          title: 'تم التحقق بنجاح',
          message: 'تعذر فتح شاشة تسجيل الدخول تلقائياً.',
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

  void goToChangePhone() {
    Get.back<void>();
  }

  @override
  void onClose() {
    _cooldownTimer?.cancel();
    otpController.dispose();
    super.onClose();
  }
}
