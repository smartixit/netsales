import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/services/session_service.dart';
import 'package:netsales/core/themes/app_motion.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/core/utils/form_validators.dart';
import 'package:netsales/features/profile/domain/entities/profile_security_params.dart';
import 'package:netsales/features/profile/domain/usecases/profile_security_use_cases.dart';
import 'package:netsales/features/profile/presentation/controllers/profile_controller.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// Coordinates profile two-factor activation and deactivation use cases.
class Profile2faController extends GetxController {
  Profile2faController({
    required this.requestTwoFactorOtpUseCase,
    required this.toggleTwoFactorUseCase,
  });

  final RequestTwoFactorOtpUseCase requestTwoFactorOtpUseCase;
  final ToggleTwoFactorUseCase toggleTwoFactorUseCase;

  final RxBool isRequestingOtp = false.obs;
  final RxBool isEnabling = false.obs;
  final RxBool isDisabling = false.obs;
  final RxInt cooldownSeconds = 0.obs;
  final RxBool canResend = true.obs;
  final RxBool hasPendingOtp = false.obs;

  final otpController = TextEditingController();
  final disablePasswordController = TextEditingController();
  final enableFormKey = GlobalKey<FormState>();
  final disableFormKey = GlobalKey<FormState>();

  Timer? _cooldownTimer;

  FormFieldValidator<String> get otpValidator =>
      FormValidators.otpValidator(length: 6);

  FormFieldValidator<String> get passwordValidator =>
      FormValidators.required(fieldName: 'كلمة المرور الحالية');

  String get maskedPhone {
    final profilePhone = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>().profile.value?.phoneNumber
        : null;
    final sessionPhone = Get.isRegistered<SessionService>()
        ? SessionService.to.currentUser?.userPhoneNumber
        : null;
    return TextFormatter.maskPhone(profilePhone ?? sessionPhone);
  }

  @override
  void onClose() {
    _cooldownTimer?.cancel();
    otpController.dispose();
    disablePasswordController.dispose();
    super.onClose();
  }

  Future<bool> requestOtpForEnable() async {
    if (isRequestingOtp.value || isClosed) return false;
    if (!canResend.value) return hasPendingOtp.value;

    var requested = false;
    try {
      isRequestingOtp.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جاري إرسال رمز التحقق...',
      );
      await requestTwoFactorOtpUseCase();
      if (isClosed) return false;

      hasPendingOtp.value = true;
      _startCooldown();
      requested = true;
    } on AppException catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر إرسال رمز التحقق',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر إرسال رمز التحقق',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'حدث خطأ أثناء إرسال رمز التحقق.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
      if (!isClosed) isRequestingOtp.value = false;
    }

    if (!requested || isClosed) return false;
    try {
      await CustomAnimationOverlay.showSuccess(
        message: 'تم إرسال رمز التحقق بنجاح.',
      );
    } catch (_) {
      CustomSnackbar.show(
        title: 'تم إرسال الرمز',
        message: 'تم إرسال رمز التحقق، لكن تعذر عرض حركة النجاح.',
        type: SnackType.info,
      );
    }
    return true;
  }

  void _startCooldown() {
    cooldownSeconds.value = 60;
    canResend.value = false;
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(AppMotion.cooldownTick, (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      if (cooldownSeconds.value > 0) cooldownSeconds.value--;
      if (cooldownSeconds.value == 0) {
        canResend.value = true;
        timer.cancel();
      }
    });
  }

  Future<void> enableTwoFactor([String? pin]) async {
    if (isEnabling.value || isClosed) return;
    if (pin != null) otpController.text = pin;
    final otp = otpController.text.trim();
    if (otp.length != 6) return;

    var enabled = false;
    try {
      isEnabling.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جارٍ تفعيل التحقق بخطوتين...',
      );
      await toggleTwoFactorUseCase(
        ToggleTwoFactorParams(enable: true, otp: otp),
      );
      if (isClosed) return;

      await _notifyProfileController(enabled: true);
      if (isClosed) return;
      _clearEnableOtpFlow();
      enabled = true;
    } on AppException catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذّر التفعيل',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذّر التفعيل',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تأكد من صحة الرمز وحاول مجدّدًا.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
      if (!isClosed) isEnabling.value = false;
    }

    if (!enabled || isClosed) return;
    try {
      await CustomAnimationOverlay.showSuccess(
        message: 'تم تفعيل التحقق بخطوتين.',
      );
    } catch (_) {
      CustomSnackbar.show(
        title: 'تم تفعيل الحماية',
        message: 'تم تفعيل التحقق بخطوتين، لكن تعذر عرض حركة النجاح.',
        type: SnackType.info,
      );
    }
    if (!isClosed) Get.back<void>();
  }

  Future<void> disableTwoFactor() async {
    if (isDisabling.value ||
        isClosed ||
        !(disableFormKey.currentState?.validate() ?? false)) {
      return;
    }

    var disabled = false;
    try {
      isDisabling.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جارٍ تعطيل التحقق بخطوتين...',
      );
      await toggleTwoFactorUseCase(
        ToggleTwoFactorParams(
          enable: false,
          currentPassword: disablePasswordController.text,
        ),
      );
      if (isClosed) return;

      await _notifyProfileController(enabled: false);
      if (isClosed) return;
      disabled = true;
    } on AppException catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذّر التعطيل',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذّر التعطيل',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تأكد من كلمة المرور وحاول مجدّدًا.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
      if (!isClosed) isDisabling.value = false;
    }

    if (!disabled || isClosed) return;
    try {
      await CustomAnimationOverlay.showSuccess(
        message: 'تم تعطيل التحقق بخطوتين.',
      );
    } catch (_) {
      CustomSnackbar.show(
        title: 'تم تعطيل الحماية',
        message: 'تم تعطيل التحقق بخطوتين، لكن تعذر عرض حركة النجاح.',
        type: SnackType.info,
      );
    }
    if (!isClosed) Get.back<void>();
  }

  void resetEnableFlow() {
    _clearEnableOtpFlow();
  }

  void _clearEnableOtpFlow() {
    otpController.clear();
    hasPendingOtp.value = false;
    cooldownSeconds.value = 0;
    canResend.value = true;
    _cooldownTimer?.cancel();
  }

  void resetDisableFlow() {
    disablePasswordController.clear();
  }

  Future<void> _notifyProfileController({required bool enabled}) async {
    if (Get.isRegistered<ProfileController>()) {
      await Get.find<ProfileController>().onTwoFactorToggled(enabled);
    }
  }
}
