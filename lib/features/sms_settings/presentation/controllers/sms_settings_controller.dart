import 'dart:async';

import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_settings_overview_entity.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';
import 'package:netsales/features/sms_settings/domain/usecases/get_sms_settings_overview_use_case.dart';
import 'package:netsales/features/sms_settings/domain/usecases/update_sms_network_settings_use_case.dart';
import 'package:netsales/features/sms_settings/domain/usecases/update_sms_provider_global_use_case.dart';

class SmsSettingsController extends GetxController {
  SmsSettingsController({
    required this.getOverviewUseCase,
    required this.updateProviderGlobalUseCase,
    required this.updateNetworkSettingsUseCase,
  });

  final GetSmsSettingsOverviewUseCase getOverviewUseCase;
  final UpdateSmsProviderGlobalUseCase updateProviderGlobalUseCase;
  final UpdateSmsNetworkSettingsUseCase updateNetworkSettingsUseCase;

  final Rxn<SmsSettingsOverviewEntity> overview =
      Rxn<SmsSettingsOverviewEntity>();
  final RxBool isLoading = false.obs;
  final RxBool isUpdatingGlobal = false.obs;
  final RxSet<int> updatingNetworkIds = <int>{}.obs;
  final RxnString errorMessage = RxnString();

  int _loadRevision = 0;

  @override
  void onInit() {
    super.onInit();
    unawaited(loadOverview());
  }

  Future<void> loadOverview() async {
    final revision = ++_loadRevision;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final result = await getOverviewUseCase();
      if (isClosed || revision != _loadRevision) return;
      overview.value = result;
    } catch (error) {
      if (isClosed || revision != _loadRevision) return;
      errorMessage.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل إعدادات الرسائل النصية.',
      );
    } finally {
      if (!isClosed && revision == _loadRevision) {
        isLoading.value = false;
      }
    }
  }

  Future<void> toggleProviderGlobal(bool enabled) async {
    if (isUpdatingGlobal.value) return;
    isUpdatingGlobal.value = true;
    try {
      await updateProviderGlobalUseCase(enabled);
      await loadOverview();
    } catch (error) {
      CustomSnackbar.show(
        title: 'تعذر تحديث الإعدادات',
        message: AppException.sanitizeMessage(error),
        type: SnackType.error,
      );
    } finally {
      isUpdatingGlobal.value = false;
    }
  }

  Future<void> toggleNetwork(int networkId, bool enabled) async {
    if (updatingNetworkIds.contains(networkId)) return;
    updatingNetworkIds.add(networkId);
    try {
      await updateNetworkSettingsUseCase(networkId, {'is_enabled': enabled});
      await loadOverview();
    } catch (error) {
      CustomSnackbar.show(
        title: 'تعذر تحديث الشبكة',
        message: AppException.sanitizeMessage(error),
        type: SnackType.error,
      );
    } finally {
      updatingNetworkIds.remove(networkId);
    }
  }

  void openNetwork(int networkId) {
    Get.toNamed<void>(AppRoutes.smsSettingsNetwork(networkId));
  }
}
