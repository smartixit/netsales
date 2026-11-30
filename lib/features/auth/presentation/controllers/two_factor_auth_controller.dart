import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/enums/app_workspace.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/workspace_service.dart';
import 'package:netsales/core/themes/app_motion.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/features/auth/domain/entities/auth_result_entity.dart';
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

    var sent = false;
    isResending.value = true;
    try {
      try {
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
          message: 'تم إرسال رمز تحقق ثنائي جديد إلى هاتفك.',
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

    AuthResultEntity? authResult;
    isLoading.value = true;
    try {
      try {
        await CustomAnimationOverlay.showLoading();
        authResult = await verifyTwoFactorUseCase.execute(
          VerifyTwoFactorParams(
            phoneNumber: phone,
            otp: otpController.text.trim(),
            deviceUuid: deviceUuid,
            fcmToken: fcmToken,
            deviceName: deviceName,
            deviceType: deviceType,
          ),
        );
      } on AppException catch (error) {
        if (!isClosed) {
          otpController.clear();
          CustomSnackbar.show(
            title: 'تعذر التحقق من الرمز',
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

      final result = authResult;
      if (result == null || isClosed) return;

      if (result.requirePasswordChange) {
        CustomSnackbar.show(
          title: 'تغيير كلمة المرور إلزامي',
          message:
              'تم الدخول بكلمة مرور مؤقتة، يرجى تعيين كلمة مرور جديدة لحسابك للمتابعة.',
          type: SnackType.warning,
        );
        try {
          await Get.offAllNamed<void>(AppRoutes.resetPassword);
        } catch (_) {
          CustomSnackbar.show(
            title: 'تم تأكيد الرمز',
            message: 'تعذر فتح شاشة تعيين كلمة المرور تلقائياً.',
            type: SnackType.warning,
          );
        }
        return;
      }

      try {
        await CustomAnimationOverlay.showSuccess(
          message: 'تم تأكيد الجهاز والمصادقة بنجاح!',
        );
      } catch (_) {
        CustomSnackbar.show(
          title: 'تم تأكيد الجهاز',
          message: 'تم توثيق الجلسة بنجاح.',
          type: SnackType.info,
        );
      }

      if (isClosed) return;
      try {
        final targetWorkspace = WorkspaceService.to.resolveWorkspaceForUser(
          result.user,
        );
        final destination = targetWorkspace == AppWorkspace.network
            ? AppRoutes.networkWorkspace
            : AppRoutes.posWorkspace;
        await Get.offAllNamed<void>(destination);
      } catch (_) {
        CustomSnackbar.show(
          title: 'تم تأكيد الجهاز',
          message: 'الجلسة موثقة، لكن تعذر فتح مساحة العمل تلقائياً.',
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
