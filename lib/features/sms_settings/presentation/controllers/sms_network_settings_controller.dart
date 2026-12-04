import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_entity.dart';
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
  final RxnString errorMessage = RxnString();
  final phoneController = TextEditingController();
  final baseUrlController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final apiTokenController = TextEditingController();
  final refreshTokenController = TextEditingController();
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
    apiTokenController.dispose();
    refreshTokenController.dispose();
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
      baseUrlController.text = result.gateway['base_url']?.toString() ?? '';
      usernameController.text = result.gateway['username']?.toString() ?? '';
      deviceIdController.text = result.gateway['device_id']?.toString() ?? '';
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

  Future<void> updateSetting(String key, dynamic value) async {
    if (isSaving.value) return;
    isSaving.value = true;
    try {
      settings.value = await updateSettingsUseCase(networkId, {key: value});
    } catch (error) {
      CustomSnackbar.show(
        title: 'تعذر حفظ الإعداد',
        message: AppException.sanitizeMessage(error),
        type: SnackType.error,
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> saveGateway() async {
    if (isSaving.value) return;
    isSaving.value = true;
    final changes = <String, dynamic>{
      'base_url': baseUrlController.text.trim(),
      'username': usernameController.text.trim(),
      'device_id': deviceIdController.text.trim(),
      'server_type': 'cloud',
      'auth_type':
          usernameController.text.trim().isNotEmpty &&
              passwordController.text.isNotEmpty
          ? 'basic'
          : 'bearer',
      'sim_number': 1,
      'skip_phone_validation': false,
      'device_active_within': 0,
    };
    if (passwordController.text.isNotEmpty) {
      changes['password'] = passwordController.text;
    }
    if (apiTokenController.text.isNotEmpty) {
      changes['api_token'] = apiTokenController.text;
    }
    if (refreshTokenController.text.isNotEmpty) {
      changes['refresh_token'] = refreshTokenController.text;
    }
    try {
      settings.value = await updateSettingsUseCase(networkId, changes);
      passwordController.clear();
      apiTokenController.clear();
      refreshTokenController.clear();
      CustomSnackbar.show(
        title: 'تم الحفظ',
        message: 'تم تحديث إعدادات البوابة.',
        type: SnackType.success,
      );
    } catch (error) {
      CustomSnackbar.show(
        title: 'تعذر حفظ البوابة',
        message: AppException.sanitizeMessage(error),
        type: SnackType.error,
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> testGateway() async {
    if (settings.value?.isEnabled != true) {
      CustomSnackbar.show(
        title: 'الرسائل معطّلة',
        message: 'فعّل الرسائل لهذه الشبكة قبل اختبار البوابة.',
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
    if (isTesting.value) return;
    isTesting.value = true;
    try {
      await testGatewayUseCase(networkId, phone);
      CustomSnackbar.show(
        title: 'نجح الاختبار',
        message: 'تم إرسال الرسالة عبر البوابة المحددة.',
        type: SnackType.success,
      );
    } catch (error) {
      CustomSnackbar.show(
        title: 'فشل الاختبار',
        message: AppException.sanitizeMessage(error),
        type: SnackType.error,
      );
    } finally {
      isTesting.value = false;
    }
  }
}
