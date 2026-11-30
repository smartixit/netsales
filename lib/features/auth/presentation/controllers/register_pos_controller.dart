import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/device_service.dart';
import 'package:netsales/core/services/public_settings_service.dart';
import 'package:netsales/core/services/push_notification_service.dart';
import 'package:netsales/core/services/sound_service.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/features/auth/domain/entities/directorate_entity.dart';
import 'package:netsales/features/auth/domain/entities/governorate_entity.dart';
import 'package:netsales/features/auth/domain/usecases/get_directorates_use_case.dart';
import 'package:netsales/features/auth/domain/usecases/get_governorates_use_case.dart';
import 'package:netsales/features/auth/domain/usecases/register_pos_use_case.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/dialogs/custom_dialog.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// متحكم شاشة تقديم طلب تسجيل نقطة بيع / وكيل جديد (RegisterPosController)
class RegisterPosController extends GetxController {
  RegisterPosController({
    required this.getGovernoratesUseCase,
    required this.getDirectoratesUseCase,
    required this.registerPosUseCase,
  });

  final GetGovernoratesUseCase getGovernoratesUseCase;
  final GetDirectoratesUseCase getDirectoratesUseCase;
  final RegisterPosUseCase registerPosUseCase;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // متحكمات حقول بيانات نقطة البيع
  final TextEditingController posNameController = TextEditingController();
  final TextEditingController posEmailController = TextEditingController();
  final TextEditingController posAddressController = TextEditingController();

  // متحكمات حقول بيانات الوكيل / المسؤول
  final TextEditingController agentNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController agentEmailController = TextEditingController();

  // قنوات القيمة التفاعلية للصور والشعارات (CustomImagePicker)
  final ValueNotifier<File?> posLogo = ValueNotifier<File?>(null);
  final ValueNotifier<File?> agentAvatar = ValueNotifier<File?>(null);

  // قنوات القيمة التفاعلية للقوائم المنسدلة (CustomDropdown)
  final selectedGovernorate = Rxn<GovernorateEntity>();
  final selectedDirectorate = Rxn<DirectorateEntity>();

  // الحالات التفاعلية
  final RxList<GovernorateEntity> governorates = <GovernorateEntity>[].obs;
  final RxList<DirectorateEntity> directorates = <DirectorateEntity>[].obs;
  final RxBool isLoadingGovernorates = false.obs;
  final RxBool isLoadingDirectorates = false.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchGovernorates();
  }

  /// جلب قائمة المحافظات المرجعية
  Future<void> fetchGovernorates() async {
    try {
      isLoadingGovernorates.value = true;
      final result = await getGovernoratesUseCase.execute();
      if (isClosed) return;
      governorates.assignAll(result);
    } catch (e) {
      final message = AppException.sanitizeMessage(e);
      if (isClosed) return;
      CustomSnackbar.show(
        type: SnackType.error,
        title: 'تعذر جلب المحافظات',
        message: message,
      );
    } finally {
      isLoadingGovernorates.value = false;
    }
  }

  /// معالج تغيير المحافظة المحددة لتحديث المديريات التابعة لها متتالياً
  Future<void> onGovernorateChanged(GovernorateEntity? gov) async {
    selectedGovernorate.value = gov;
    selectedDirectorate.value = null;
    directorates.clear();

    if (gov == null) return;

    try {
      isLoadingDirectorates.value = true;
      final result = await getDirectoratesUseCase.execute(gov.governorateId);
      if (isClosed) return;
      directorates.assignAll(result);
    } catch (e) {
      final message = AppException.sanitizeMessage(e);
      if (isClosed) return;
      CustomSnackbar.show(
        type: SnackType.error,
        title: 'تعذر جلب المديريات',
        message: message,
      );
    } finally {
      isLoadingDirectorates.value = false;
    }
  }

  /// معالج اختيار المديرية
  void onDirectorateChanged(DirectorateEntity? dir) {
    selectedDirectorate.value = dir;
  }

  /// إرسال طلب تسجيل نقطة البيع
  Future<void> submitRegistration() async {
    if (isLoading.value || isClosed) return;
    final form = formKey.currentState;
    if (form == null || !form.validate()) return;

    String? confirmationMessage;
    var submitted = false;
    isLoading.value = true;
    try {
      try {
        await CustomAnimationOverlay.showLoading(
          message: 'جاري إرسال طلب تسجيل نقطة البيع...',
        );
        final device = DeviceService.to;
        final fcmToken = await PushNotificationService.instance
            .getOrFetchFcmToken();
        if (isClosed) return;

        final params = RegisterPosParams(
          posName: posNameController.text.trim(),
          governorateId: selectedGovernorate.value!.governorateId,
          directorateId: selectedDirectorate.value!.directorateId,
          posEmail: posEmailController.text.trim().isEmpty
              ? null
              : posEmailController.text.trim(),
          posAddress: posAddressController.text.trim().isEmpty
              ? null
              : posAddressController.text.trim(),
          posProfileLogoPath: posLogo.value?.path,
          userFullName: agentNameController.text.trim(),
          userPhoneNumber: phoneController.text.trim(),
          userPassword: passwordController.text,
          userEmail: agentEmailController.text.trim().isEmpty
              ? null
              : agentEmailController.text.trim(),
          userProfileLogoPath: agentAvatar.value?.path,
          deviceUuid: device.deviceUuid,
          fcmToken: fcmToken,
          deviceName: device.deviceName,
          deviceType: device.deviceType,
        );
        final result = await registerPosUseCase.execute(params);
        confirmationMessage = result.message;
        submitted = true;
      } on AppException catch (error) {
        if (!isClosed) {
          CustomSnackbar.show(
            type: SnackType.error,
            title: 'تعذر إتمام طلب التسجيل',
            message: error.message,
          );
        }
      } catch (error) {
        if (!isClosed) {
          CustomSnackbar.show(
            type: SnackType.error,
            title: 'تعذر إتمام طلب التسجيل',
            message: AppException.sanitizeMessage(error),
          );
        }
      } finally {
        if (CustomAnimationOverlay.isShowing) {
          await CustomAnimationOverlay.hide();
        }
      }

      if (!submitted || isClosed) return;
      try {
        await CustomAnimationOverlay.showSuccess(
          message: 'تم استلام طلب تسجيل نقطة البيع بنجاح.',
        );
      } catch (_) {
        CustomSnackbar.show(
          title: 'تم استلام طلب التسجيل',
          message: 'تم إرسال طلب نقطة البيع بنجاح.',
          type: SnackType.info,
        );
      }
      try {
        await SoundService.instance.playSound(
          soundPath: 'sounds/netsales_success.wav',
        );
      } catch (_) {}

      if (isClosed) return;
      try {
        await CustomDialog.showPending(
          title: 'تم استلام طلبكم بنجاح',
          message:
              '${confirmationMessage ?? 'تم استلام الطلب.'}\nيتم تدقيق ومراجعة الطلب والاعتماد عادة خلال ساعتين إلى 24 ساعة عمل.',
          confirmLabel: 'الانتقال لتسجيل الدخول',
          secondaryActionLabel: 'هل لديك استفسار؟ تواصل مع الدعم',
          secondaryActionIcon: Icons.support_agent_rounded,
          onSecondaryAction: () => UrlLauncherService.openWhatsApp(
            phoneNumber: PublicSettingsService.instance.supportWhatsApp,
            message:
                'مرحباً فريق الدعم، لقد قمت بتقديم طلب تسجيل نقطة بيع جديدة في نظام NetSales وأود الاستفسار عن حالة الطلب.',
          ),
          onConfirm: () => Get.offAllNamed<void>(AppRoutes.login),
        );
        if (!isClosed && Get.currentRoute != AppRoutes.login) {
          await Get.offAllNamed<void>(AppRoutes.login);
        }
      } catch (_) {
        CustomSnackbar.show(
          title: 'تم استلام طلب التسجيل',
          message: 'سيتم تدقيق الطلب. يمكنك الانتقال لتسجيل الدخول لاحقاً.',
          type: SnackType.info,
        );
        if (!isClosed) await Get.offAllNamed<void>(AppRoutes.login);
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
    posNameController.dispose();
    posEmailController.dispose();
    posAddressController.dispose();
    agentNameController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    agentEmailController.dispose();
    posLogo.dispose();
    agentAvatar.dispose();
    super.onClose();
  }
}
