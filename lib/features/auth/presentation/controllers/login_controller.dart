import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/credential_service.dart';
import 'package:netsales/core/services/device_service.dart';
import 'package:netsales/core/services/push_notification_service.dart';
import 'package:netsales/features/auth/domain/usecases/login_use_case.dart';
import 'package:netsales/features/auth/presentation/widgets/register/pending_support_dialog_content.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/dialogs/custom_dialog.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// متحكم واجهة تسجيل الدخول (LoginController)
class LoginController extends GetxController {
  LoginController({required this.loginUseCase});

  final LoginUseCase loginUseCase;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool isPasswordVisible = false.obs;
  final RxBool canCheckBiometrics = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initBiometricsAndSavedCredentials();
  }

  /// فحص دعم المقاييس الحيوية واستعادة الاعتمادات المحفوظة بأمان
  Future<void> _initBiometricsAndSavedCredentials() async {
    try {
      final canAuthenticate = await CredentialService.instance
          .canAuthenticateWithBiometrics();
      if (isClosed) return;
      canCheckBiometrics.value = canAuthenticate;

      // استعادة الاعتمادات المحفوظة بشكل مشفر وتعبئة رقم الهاتف إن وُجد
      final savedPhone = await CredentialService.instance.getSavedPhone();
      if (isClosed) return;
      if (savedPhone != null &&
          savedPhone.isNotEmpty &&
          phoneController.text.isEmpty) {
        phoneController.text = savedPhone;
      }
    } catch (_) {
      if (isClosed) return;
      canCheckBiometrics.value = false;
    }
  }

  /// تسجيل الدخول السريع عبر المقاييس الحيوية (بصمة الإصبع / الوجه)
  Future<void> authenticateWithBiometrics() async {
    final result = await CredentialService.instance.authenticate(
      reason: 'يرجى تأكيد هويتك للمتابعة إلى حسابك',
    );
    // قد تُزال الشاشة أثناء نافذة التحقق الحيوي، فتُحرَّر متحكمات النص في onClose.
    if (isClosed) return;

    if (result.isSuccess) {
      final savedCreds = await CredentialService.instance.getSavedCredentials();
      // نفس الحارس بعد كل عملية غير متزامنة قبل أي كتابة في متحكمات النص.
      if (isClosed) return;

      if (savedCreds != null) {
        phoneController.text = savedCreds.phone;
        passwordController.text = savedCreds.password;
        await submitLogin();
      } else if (phoneController.text.trim().isNotEmpty &&
          passwordController.text.trim().isNotEmpty) {
        await submitLogin();
      } else {
        CustomSnackbar.show(
          title: 'المقاييس الحيوية مؤكدة',
          message: 'يرجى إدخال كلمة المرور لتسجيل الدخول أول مرة وحفظ الاعتمادات بأمان.',
          type: SnackType.info,
        );
      }
    } else if (result.status != BiometricAuthStatus.canceled) {
      CustomSnackbar.show(
        title: 'تعذر التحقق الحيوي',
        message:
            result.errorMessage ?? 'يرجى استخدام كلمة المرور لتسجيل الدخول.',
        type: SnackType.warning,
      );
    }
  }

  /// تبديل إظهار وإخفاء كلمة المرور
  void togglePasswordVisibility() {
    isPasswordVisible.toggle();
  }

  /// إرسال طلب تسجيل الدخول المتكامل
  Future<void> submitLogin() async {
    if (isLoading.value) return;
    final form = formKey.currentState;
    if (form == null || !form.validate()) return;

    try {
      isLoading.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جاري تسجيل الدخول...',
      );

      final device = DeviceService.to;
      final fcmToken = await PushNotificationService.instance
          .getOrFetchFcmToken();
      if (isClosed) return;

      final result = await loginUseCase.execute(
        LoginParams(
          phoneNumber: phoneController.text,
          password: passwordController.text,
          deviceUuid: device.deviceUuid,
          fcmToken: fcmToken,
          deviceName: device.deviceName,
          deviceType: device.deviceType,
        ),
      );
      if (isClosed) return;

      if (result.require2fa) {
        if (CustomAnimationOverlay.isShowing) {
          await CustomAnimationOverlay.hide();
        }
        await Get.toNamed<void>(
          AppRoutes.twoFactorAuth,
          arguments: {
            'phone': phoneController.text,
            'device_uuid': device.deviceUuid,
            'device_name': device.deviceName,
            'device_type': device.deviceType,
            'fcm_token': fcmToken,
            if (result.message != null && result.message!.isNotEmpty)
              'message': result.message,
          },
        );
        return;
      }

      if (result.requirePasswordChange) {
        if (CustomAnimationOverlay.isShowing) {
          await CustomAnimationOverlay.hide();
        }
        CustomSnackbar.show(
          title: 'تغيير كلمة المرور إلزامي',
          message:
              'تم الدخول بكلمة مرور مؤقتة، يرجى تعيين كلمة مرور جديدة لحسابك للمتابعة.',
          type: SnackType.warning,
        );
        await Get.offAllNamed<void>(
          AppRoutes.resetPassword,
          arguments: {
            'is_forced': true,
            'phone': phoneController.text,
            'current_password': passwordController.text,
          },
        );
        return;
      }

      await CredentialService.instance.saveCredentials(
        phone: phoneController.text.trim(),
        password: passwordController.text,
      );
      await CustomAnimationOverlay.showSuccess(
        message: 'تم تسجيل الدخول بنجاح. مرحباً بك!',
      );
      if (isClosed) return;
      await Get.offAllNamed<void>(AppRoutes.dashboard);
    } on AppException catch (error) {
      if (isClosed) return;
      final message = error.message;
      if (message.contains('قيد المراجعة')) {
        if (CustomAnimationOverlay.isShowing) {
          await CustomAnimationOverlay.hide();
        }
        await _showPendingSupportDialog(message);
        return;
      }
      CustomSnackbar.show(
        title: 'تعذر تسجيل الدخول',
        message: message,
        type: SnackType.error,
      );
    } catch (error) {
      if (isClosed) return;
      final message = AppException.sanitizeMessage(error);
      if (message.contains('قيد المراجعة')) {
        if (CustomAnimationOverlay.isShowing) {
          await CustomAnimationOverlay.hide();
        }
        await _showPendingSupportDialog(message);
        return;
      }
      CustomSnackbar.show(
        title: 'خطأ غير متوقع',
        message: message,
        type: SnackType.error,
      );
    } finally {
      if (!isClosed) isLoading.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }
  }

  Future<void> _showPendingSupportDialog(String message) async {
    await CustomDialog.show(
      type: DialogType.pending,
      title: 'طلبكم قيد المراجعة والاعتماد',
      content: PendingSupportDialogContent(
        message: message,
        phone: phoneController.text.trim(),
      ),
      cancelLabel: 'إغلاق',
    );
  }

  /// التوجيه لصفحة استعادة كلمة المرور
  void goToForgotPassword() {
    Get.offNamed<void>(AppRoutes.forgotPassword);
  }

  /// التوجيه لصفحة اختيار نوع الحساب الجديد
  void goToRegister() {
    Get.offNamed<void>(AppRoutes.welcome);
  }

  @override
  void onClose() {
    phoneController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
