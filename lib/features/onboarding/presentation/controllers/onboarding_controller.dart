import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/theme_service.dart';
import 'package:netsales/core/themes/app_motion.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';
import 'package:netsales/features/onboarding/domain/entities/onboarding_item_entity.dart';
import 'package:netsales/features/onboarding/domain/usecases/complete_onboarding_use_case.dart';
import 'package:netsales/features/onboarding/domain/usecases/get_onboarding_items_use_case.dart';

/// متحكم جولة التعريف التفاعلية (OnboardingController)
/// يتلقى البيانات وينفذ الإجراءات حصراً عبر حالات الاستخدام (Use Cases)
class OnboardingController extends GetxController {
  final GetOnboardingItemsUseCase _getOnboardingItemsUseCase;
  final CompleteOnboardingUseCase _completeOnboardingUseCase;

  OnboardingController({
    required this._getOnboardingItemsUseCase,
    required this._completeOnboardingUseCase,
  });

  final PageController pageController = PageController();
  final RxInt currentPage = 0.obs;
  final RxBool isCompleting = false.obs;

  late final List<OnboardingItemEntity> items;

  bool get isLastPage => currentPage.value == items.length - 1;

  late ThemeService theme;

  @override
  void onInit() {
    super.onInit();
    theme = ThemeService.to;
    // جلب شرائح العرض من خلال حالة الاستخدام الدومينية
    items = _getOnboardingItemsUseCase();
  }

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void nextPage() {
    if (isLastPage) {
      completeOnboarding();
    } else {
      pageController.nextPage(
        duration: AppMotion.page,
        curve: AppMotion.emphasized,
      );
    }
  }

  Future<void> skip() async {
    await completeOnboarding();
  }

  Future<void> completeOnboarding() async {
    if (isCompleting.value || isClosed) return;

    try {
      isCompleting.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جارٍ حفظ إتمام جولة التعريف...',
      );
      await _completeOnboardingUseCase();
      if (isClosed) return;

      await CustomAnimationOverlay.showSuccess(
        message: 'تم حفظ تفضيلك بنجاح.',
      );
      if (isClosed) return;
      await Get.offNamed<void>(AppRoutes.welcome);
    } on AppException catch (error) {
      if (isClosed) return;
      CustomSnackbar.show(
        title: 'تعذر إكمال جولة التعريف',
        message: error.message,
        type: SnackType.error,
      );
    } catch (error) {
      if (isClosed) return;
      CustomSnackbar.show(
        title: 'تعذر إكمال جولة التعريف',
        message: AppException.sanitizeMessage(error),
        type: SnackType.error,
      );
    } finally {
      if (!isClosed) isCompleting.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
