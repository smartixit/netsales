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
    if (isLoading.value) return;
    final form = formKey.currentState;
    if (form == null || !form.validate()) return;

    try {
      isLoading.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جاري إرسال رمز استعادة كلمة المرور...',
      );

      final phone = phoneController.text.trim();
      await requestPasswordResetUseCase.execute(phone);
      if (isClosed) return;

      await CustomAnimationOverlay.showSuccess(
        message: 'تم إرسال رمز التحقق بنجاح!',
      );
      if (isClosed) return;

      await Get.toNamed<void>(AppRoutes.verifyOtp, arguments: {'phone': phone});
    } on AppException catch (error) {
      if (isClosed) return;
      CustomSnackbar.show(
        title: 'تعذر إرسال الرمز',
        message: error.message,
        type: SnackType.error,
      );
    } catch (error) {
      if (isClosed) return;
      CustomSnackbar.show(
        title: 'خطأ غير متوقع',
        message: AppException.sanitizeMessage(error),
        type: SnackType.error,
      );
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
