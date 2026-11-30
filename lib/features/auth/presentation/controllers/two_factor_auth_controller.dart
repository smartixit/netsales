import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/enums/app_workspace.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/workspace_service.dart';
import 'package:netsales/core/themes/app_motion.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/features/auth/domain/usecases/resend_otp_use_case.dart';
import 'package:netsales/features/auth/domain/usecases/verify_two_factor_use_case.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// متحكم شاشة التحقق بخطوتين وتأكيد ربط الجهاز (TwoFactorAuthController)
class TwoFactorAuthController extends GetxController {
  TwoFactorAuthController({
    required this.verifyTwoFactorUseCase,
    required this.resendOtpUseCase,
  });

  final VerifyTwoFactorUseCase verifyTwoFactorUseCase;
  final ResendOtpUseCase resendOtpUseCase;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController otpController = TextEditingController();

  late final String phone;
  late final String deviceUuid;
  late final String fcmToken;
  String? deviceName;
  String? deviceType;
  String? initialMessage;

  final RxBool isLoading = false.obs;
  final RxBool isResending = false.obs;

  // مؤقت التهدئة لإعادة إرسال رمز التحقق بخطوتين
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
    if (args is Map) {
      phone = args['phone']?.toString() ?? '';
      deviceUuid = args['device_uuid']?.toString() ?? '';
      fcmToken = args['fcm_token']?.toString() ?? '';
      deviceName = args['device_name']?.toString();
      deviceType = args['device_type']?.toString();
      initialMessage = args['message']?.toString();
    } else {
      phone = '';
      deviceUuid = '';
      fcmToken = '';
    }
    _startCooldownTimer();
  }

  /// إخفاء أرقام الهاتف لحماية الخصوصية والأمان السيادي
  String get maskedPhone => TextFormatter.maskPhone(phone);

  /// اسم الجهاز للعرض التوجيهي
  String get displayDeviceName {
    if (deviceName != null && deviceName!.trim().isNotEmpty) {
      return deviceName!.trim();
    }
    return 'جهاز غير معروف';
  }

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

  /// إعادة إرسال رمز التحقق الثنائي عبر OTP_2FA
  Future<void> resendOtp() async {
    if (!canResend.value || isResending.value || isClosed) return;

    try {
      isResending.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جارٍ إعادة إرسال رمز التحقق الثنائي...',
      );
      await resendOtpUseCase.execute(
        ResendOtpParams(
          phoneNumber: phone,
          otpType: 'OTP_2FA',
          deviceUuid: deviceUuid,
        ),
      );
      if (isClosed) return;

      _startCooldownTimer();
      await CustomAnimationOverlay.showSuccess(
        message: 'تم إرسال رمز تحقق ثنائي جديد إلى هاتفك.',
      );
    } on AppException catch (error) {
      if (isClosed) return;
      CustomSnackbar.show(
        title: 'تعذر إعادة الإرسال',
        message: error.message,
        type: SnackType.error,
      );
    } catch (error) {
      if (isClosed) return;
      CustomSnackbar.show(
        title: 'تعذر إعادة الإرسال',
        message: AppException.sanitizeMessage(error),
        type: SnackType.error,
      );
    } finally {
      if (!isClosed) isResending.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }
  }

  Future<void> submitOtp([String? pin]) async {
    if (pin != null && pin.isNotEmpty) {
      otpController.text = pin;
    }

    final form = formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    try {
      isLoading.value = true;
      await CustomAnimationOverlay.showLoading();

      final result = await verifyTwoFactorUseCase.execute(
        VerifyTwoFactorParams(
          phoneNumber: phone,
          otp: otpController.text.trim(),
          deviceUuid: deviceUuid,
          fcmToken: fcmToken,
          deviceName: deviceName,
          deviceType: deviceType,
        ),
      );

      // الحارس يمنع التنقّل وعرض النجاح بعد إغلاق الشاشة أثناء الطلب.
      if (isClosed) return;

      // فحص بوابة تغيير كلمة المرور الإلزامي
      if (result.requirePasswordChange) {
        await CustomAnimationOverlay.hide();
        if (isClosed) return;
        CustomSnackbar.show(
          title: 'تغيير كلمة المرور إلزامي',
          message: 'تم الدخول بكلمة مرور مؤقتة، يرجى تعيين كلمة مرور جديدة لحسابك للمتابعة.',
          type: SnackType.warning,
        );
        await Get.offAllNamed<void>(AppRoutes.resetPassword);
        return;
      }

      await CustomAnimationOverlay.showSuccess(
        message: 'تم تأكيد الجهاز والمصادقة بنجاح!',
      );

      if (isClosed) return;
      final targetWorkspace = WorkspaceService.to.resolveWorkspaceForUser(
        result.user,
      );
      final destination = targetWorkspace == AppWorkspace.network
          ? AppRoutes.networkWorkspace
          : AppRoutes.posWorkspace;
      await Get.offAllNamed<void>(destination);
    } catch (error) {
      await CustomAnimationOverlay.hide();
      // الحارس يمنع الكتابة في متحكم OTP محرَّر بعد إغلاق الشاشة أثناء الطلب.
      if (isClosed) return;
      otpController.clear();
      final cleanMessage = AppException.sanitizeMessage(error);
      CustomSnackbar.show(
        title: 'رمز التحقق غير صحيح',
        message: cleanMessage,
        type: SnackType.error,
      );
    } finally {
      isLoading.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }
  }

  void cancelAndGoBack() {
    Get.back<void>();
  }

  @override
  void onClose() {
    _cooldownTimer?.cancel();
    otpController.dispose();
    super.onClose();
  }
}
