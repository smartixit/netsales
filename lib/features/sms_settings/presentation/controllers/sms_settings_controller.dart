import 'dart:async';

import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_update_entity.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_settings_overview_entity.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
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
  final RxBool isRefreshingNetworks = false.obs;
  final RxBool isMutating = false.obs;
  final RxBool isUpdatingGlobal = false.obs;
  final RxSet<int> updatingNetworkIds = <int>{}.obs;
  final RxnString errorMessage = RxnString();

  int _loadRevision = 0;

  @override
  void onInit() {
    super.onInit();
    unawaited(loadOverview());
  }

  Future<void> loadOverview({bool showNetworkSkeleton = false}) async {
    final revision = ++_loadRevision;
    isLoading.value = true;
    isRefreshingNetworks.value =
        showNetworkSkeleton && overview.value != null;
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
        isRefreshingNetworks.value = false;
      }
    }
  }

  Future<void> toggleProviderGlobal(bool enabled) async {
    if (isClosed || isMutating.value || overview.value?.networks.isEmpty != false) {
      return;
    }

    var updated = false;
    var successMessage = '';

    try {
      isMutating.value = true;
      isUpdatingGlobal.value = true;
      await CustomAnimationOverlay.showLoading(
        message: enabled
            ? 'جاري تفعيل الرسائل لجميع شبكاتك...'
            : 'جاري إيقاف الرسائل لجميع شبكاتك...',
      );

      final result = await updateProviderGlobalUseCase(enabled);
      if (isClosed) return;

      successMessage = result.message;
      updated = true;
      await loadOverview();
    } catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر تحديث إعدادات الرسائل',
          message: AppException.sanitizeMessage(error),
          type: SnackType.error,
        );
      }
    } finally {
      if (!isClosed) {
        isUpdatingGlobal.value = false;
        isMutating.value = false;
      }
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }

    if (updated && !isClosed) {
      await CustomAnimationOverlay.showSuccess(message: successMessage);
    }
  }

  Future<void> toggleNetwork(int networkId, bool enabled) async {
    if (isClosed || isMutating.value) return;

    var updated = false;
    var successMessage = '';

    try {
      isMutating.value = true;
      updatingNetworkIds.add(networkId);
      await CustomAnimationOverlay.showLoading(
        message: enabled
            ? 'جاري تفعيل الرسائل لهذه الشبكة...'
            : 'جاري إيقاف الرسائل لهذه الشبكة...',
      );

      final result = await updateNetworkSettingsUseCase(
        networkId,
        SmsNetworkSettingsUpdateEntity.networkEnabled(enabled),
      );
      if (isClosed) return;

      successMessage = result.message;
      updated = true;
      await loadOverview();
    } catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر تحديث إعدادات الشبكة',
          message: AppException.sanitizeMessage(error),
          type: SnackType.error,
        );
      }
    } finally {
      if (!isClosed) {
        updatingNetworkIds.remove(networkId);
        isMutating.value = false;
      }
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }

    if (updated && !isClosed) {
      await CustomAnimationOverlay.showSuccess(message: successMessage);
    }
  }

  void openNetwork(int networkId) {
    if (isMutating.value) return;
    Get.toNamed<void>(AppRoutes.smsSettingsNetwork(networkId));
  }
}
