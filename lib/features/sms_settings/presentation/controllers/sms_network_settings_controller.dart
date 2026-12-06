import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_gateway_settings_update_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_message_preference.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_update_entity.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';
import 'package:netsales/features/sms_settings/domain/usecases/get_sms_network_settings_use_case.dart';
import 'package:netsales/features/sms_settings/domain/usecases/test_sms_network_gateway_use_case.dart';
import 'package:netsales/features/sms_settings/domain/usecases/update_sms_network_settings_use_case.dart';

class SmsNetworkSettingsController extends GetxController {
  SmsNetworkSettingsController({
    required this.networkId,
    required this.getSettingsUseCase,
    required this.updateSettingsUseCase,
    required this.testGatewayUseCase,
  });

  final int networkId;
  final GetSmsNetworkSettingsUseCase getSettingsUseCase;
  final UpdateSmsNetworkSettingsUseCase updateSettingsUseCase;
  final TestSmsNetworkGatewayUseCase testGatewayUseCase;

  final Rxn<SmsNetworkSettingsEntity> settings =
      Rxn<SmsNetworkSettingsEntity>();
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isTesting = false.obs;
  final RxBool isMutating = false.obs;
  final RxnString errorMessage = RxnString();

  final GlobalKey<FormState> gatewayFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> testPhoneFormKey = GlobalKey<FormState>();
  final phoneController = TextEditingController();
  final baseUrlController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final deviceIdController = TextEditingController();

  int _revision = 0;

  @override
  void onInit() {
    super.onInit();
    unawaited(loadSettings());
  }

  @override
  void onClose() {
    phoneController.dispose();
    baseUrlController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    deviceIdController.dispose();
    super.onClose();
  }

  Future<void> loadSettings() async {
    final revision = ++_revision;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final result = await getSettingsUseCase(networkId);
      if (isClosed || revision != _revision) return;
      settings.value = result;
      _syncGatewayControllers(result);
    } catch (error) {
      if (isClosed || revision != _revision) return;
      errorMessage.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل إعدادات الشبكة.',
      );
    } finally {
      if (!isClosed && revision == _revision) isLoading.value = false;
    }
  }

  Future<bool> updateNetworkEnabled(bool enabled) {
    return _updateSettings(
      SmsNetworkSettingsUpdateEntity.networkEnabled(enabled),
      loadingMessage: enabled
          ? 'جاري تفعيل الرسائل لهذه الشبكة...'
          : 'جاري إيقاف الرسائل لهذه الشبكة...',
    );
  }

  Future<bool> updateMessagePreference(
    SmsMessagePreference preference,
    bool enabled,
  ) {
    return _updateSettings(
      SmsNetworkSettingsUpdateEntity.messagePreference(
        preference: preference,
        enabled: enabled,
      ),
      loadingMessage: enabled
          ? 'جاري تفعيل نوع الإشعار...'
          : 'جاري إيقاف نوع الإشعار...',
    );
  }

  Future<bool> _updateSettings(
    SmsNetworkSettingsUpdateEntity update, {
    required String loadingMessage,
  }) async {
    if (isClosed ||
        isMutating.value ||
        settings.value?.isNetworkActive != true) {
      return false;
    }

    var updated = false;
    var successMessage = '';

    try {
      isMutating.value = true;
      isSaving.value = true;
      await CustomAnimationOverlay.showLoading(message: loadingMessage);

      final result = await updateSettingsUseCase(networkId, update);
      if (isClosed) return false;

      settings.value = result.settings;
      _syncGatewayControllers(result.settings);
      successMessage = result.message;
      updated = true;
    } catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر حفظ إعداد الرسائل',
          message: AppException.sanitizeMessage(error),
          type: SnackType.error,
        );
      }
    } finally {
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }

    if (updated && !isClosed) {
      try {
        await CustomAnimationOverlay.showSuccess(message: successMessage);
      } finally {
        if (!isClosed) {
          isSaving.value = false;
          isMutating.value = false;
        }
      }
    } else if (!isClosed) {
      isSaving.value = false;
      isMutating.value = false;
    }
    return updated;
  }

  Future<void> saveGateway() async {
    if (isClosed || isMutating.value) return;
    if (gatewayFormKey.currentState?.validate() != true) return;

    final currentGateway = settings.value?.customGateway;
    final username = usernameController.text.trim();
    final password = passwordController.text;
    final hasStoredToken =
        currentGateway?.hasApiToken == true ||
        currentGateway?.hasRefreshToken == true;
    final hasSavedPassword = currentGateway?.hasPassword == true;
    final previousUsername = currentGateway?.username?.trim() ?? '';
    final usernameChanged =
        username.isNotEmpty && username != previousUsername;
    final canReuseSavedPassword = hasSavedPassword && !usernameChanged;

    final hasValidCredentials =
        (hasStoredToken && !usernameChanged) ||
        (username.isNotEmpty &&
            (password.isNotEmpty || canReuseSavedPassword));

    if (!hasValidCredentials) {
      CustomSnackbar.show(
        title: 'بيانات اعتماد البوابة غير مكتملة',
        message: 'أدخل اسم المستخدم وكلمة المرور لحساب بوابة الرسائل.',
        type: SnackType.warning,
      );
      return;
    }

    final result = await _updateSettings(
      SmsNetworkSettingsUpdateEntity.gateway(
        SmsGatewaySettingsUpdateEntity(
          baseUrl: baseUrlController.text.trim(),
          username: username.isEmpty ? null : username,
          password: password.isEmpty ? null : password,
          deviceId: deviceIdController.text.trim(),
        ),
      ),
      loadingMessage: 'جاري حفظ إعدادات بوابة الرسائل...',
    );

    if (result && !isClosed) passwordController.clear();
  }

  Future<void> testGateway() async {
    final currentSettings = settings.value;
    if (currentSettings == null ||
        !currentSettings.platformSmsEnabled ||
        !currentSettings.isNetworkActive ||
        !currentSettings.isEnabled) {
      CustomSnackbar.show(
        title: 'الرسائل غير متاحة',
        message: 'تأكد من تفعيل الرسائل على مستوى المنصة والشبكة أولاً.',
        type: SnackType.warning,
      );
      return;
    }

    final phone = phoneController.text.trim();
    if (phone.isEmpty) {
      CustomSnackbar.show(
        title: 'رقم الهاتف مطلوب',
        message: 'أدخل رقم الهاتف الذي تريد إرسال الرسالة التجريبية إليه.',
        type: SnackType.warning,
      );
      return;
    }
    if (isClosed || isMutating.value) return;

    var sent = false;
    var successMessage = '';

    try {
      isMutating.value = true;
      isTesting.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جاري اختبار بوابة الرسائل...',
      );

      final result = await testGatewayUseCase(networkId, phone);
      if (isClosed) return;
      sent = result.sent;
      successMessage = result.message;
    } catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'فشل اختبار البوابة',
          message: AppException.sanitizeMessage(error),
          type: SnackType.error,
        );
      }
    } finally {
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }

    if (sent && !isClosed) {
      try {
        await CustomAnimationOverlay.showSuccess(message: successMessage);
      } finally {
        if (!isClosed) {
          isTesting.value = false;
          isMutating.value = false;
        }
      }
    } else if (!isClosed) {
      isTesting.value = false;
      isMutating.value = false;
    }
  }

  void _syncGatewayControllers(SmsNetworkSettingsEntity value) {
    baseUrlController.text = value.customGateway.baseUrl;
    usernameController.text = value.customGateway.username ?? '';
    passwordController.clear();
    deviceIdController.text = value.customGateway.deviceId ?? '';
  }
}
