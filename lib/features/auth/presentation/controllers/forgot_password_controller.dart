import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/features/auth/domain/usecases/request_password_reset_use_case.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// متحكم شاشة طلب استعادة كلمة المرور (ForgotPasswordController)
class ForgotPasswordController extends GetxController {
  ForgotPasswordController({required this.requestPasswordResetUseCase});

  final RequestPasswordResetUseCase requestPasswordResetUseCase;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController phoneController = TextEditingController();

  final RxBool isLoading = false.obs;

  /// إرسال طلب رمز التحقق
  Future<void> submit() async {
    if (isLoading.value || isClosed) return;
    final form = formKey.currentState;
    if (form == null || !form.validate()) return;

    final phone = phoneController.text.trim();
    var requested = false;
    isLoading.value = true;
    try {
      try {
        await CustomAnimationOverlay.showLoading(
          message: 'جاري إرسال رمز استعادة كلمة المرور...',
        );
        await requestPasswordResetUseCase.execute(phone);
        requested = true;
      } on AppException catch (error) {
        if (!isClosed) {
          CustomSnackbar.show(
            title: 'تعذر إرسال الرمز',
            message: error.message,
            type: SnackType.error,
          );
        }
      } catch (error) {
        if (!isClosed) {
          CustomSnackbar.show(
            title: 'تعذر إرسال الرمز',
            message: AppException.sanitizeMessage(error),
            type: SnackType.error,
          );
        }
      } finally {
        if (CustomAnimationOverlay.isShowing) {
          await CustomAnimationOverlay.hide();
        }
      }

      if (!requested || isClosed) return;
      try {
        await CustomAnimationOverlay.showSuccess(
          message: 'تم إرسال رمز التحقق بنجاح!',
        );
      } catch (_) {
        CustomSnackbar.show(
          title: 'تم إرسال الرمز',
          message: 'تم إرسال رمز التحقق، لكن تعذر عرض حركة النجاح.',
          type: SnackType.info,
        );
      }
      if (isClosed) return;
      try {
        await Get.toNamed<void>(
          AppRoutes.verifyOtp,
          arguments: {'phone': phone},
        );
      } catch (_) {
        CustomSnackbar.show(
          title: 'تم إرسال الرمز',
          message: 'تم الإرسال. افتح شاشة التحقق لإدخال الرمز المرسل.',
          type: SnackType.info,
        );
      }
    } finally {
      if (!isClosed) isLoading.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }
  }

  void goToLogin() {
    Get.offNamed<void>(AppRoutes.login);
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }
}
