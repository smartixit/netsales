import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/features/catalog/domain/entities/package_entity.dart';
import 'package:netsales/features/catalog/domain/entities/package_pos_discount_entity.dart';
import 'package:netsales/features/catalog/domain/usecases/delete_package_use_case.dart';
import 'package:netsales/features/catalog/domain/usecases/get_package_details_use_case.dart';
import 'package:netsales/features/catalog/domain/usecases/get_package_pos_discounts_use_case.dart';
import 'package:netsales/features/catalog/domain/usecases/toggle_package_status_use_case.dart';
import 'package:netsales/features/catalog/presentation/controllers/package_catalog_controller.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// متحكم تفاصيل باقة كروت الإنترنت المستقل (PackageDetailsController)
class PackageDetailsController extends GetxController {
  final GetPackageDetailsUseCase getPackageDetailsUseCase;
  final GetPackagePosDiscountsUseCase getPackagePosDiscountsUseCase;
  final TogglePackageStatusUseCase togglePackageStatusUseCase;
  final DeletePackageUseCase deletePackageUseCase;

  PackageDetailsController({
    required this.getPackageDetailsUseCase,
    required this.getPackagePosDiscountsUseCase,
    required this.togglePackageStatusUseCase,
    required this.deletePackageUseCase,
  });

  final package = Rxn<PackageEntity>();
  final isLoading = false.obs;
  final isTogglingStatus = false.obs;
  final isDeleting = false.obs;
  final errorMessage = RxnString();
  final selectedDetailsTab = 0.obs;
  final posDiscounts = <PackagePosDiscountEntity>[].obs;
  final isLoadingPosDiscounts = false.obs;
  final isLoadingMorePosDiscounts = false.obs;
  final posDiscountsError = RxnString();
  final posDiscountsNextCursor = RxnString();
  final posDiscountSearchController = TextEditingController();
  Timer? _searchTimer;
  int _requestRevision = 0;
  final selectedActivationFilter = 0.obs;
  final selectedValidityFilter = 0.obs;

  String? get activationStatus => switch (selectedActivationFilter.value) {
    1 => 'true',
    2 => 'false',
    _ => null,
  };
  String? get validityStateFilter => switch (selectedValidityFilter.value) {
    1 => 'EFFECTIVE',
    2 => 'SCHEDULED',
    3 => 'EXPIRED',
    4 => 'DISABLED',
    _ => null,
  };
  bool get hasMorePosDiscounts =>
      posDiscountsNextCursor.value?.isNotEmpty ?? false;

  bool get canEditPackage =>
      PermissionService.instance.can(AppPermissions.voucherPackagesEdit);

  bool get canDeletePackage =>
      PermissionService.instance.can(AppPermissions.voucherPackagesDelete);

  @override
  void onInit() {
    super.onInit();
    _initializeDetails();
  }

  void _initializeDetails() {
    final dynamic args = Get.arguments;
    if (args is PackageEntity) {
      package.value = args;
      fetchDetails(args.packageId, showSkeleton: false);
      return;
    }

    final idParam = Get.parameters['id'];
    if (idParam != null && int.tryParse(idParam) != null) {
      fetchDetails(int.parse(idParam), showSkeleton: true);
    }
  }

  /// جلب تفاصيل الباقة المحدثة من الخادم
  Future<void> fetchDetails(int packageId, {bool showSkeleton = true}) async {
    try {
      if (showSkeleton) isLoading.value = true;
      errorMessage.value = null;

      final result = await getPackageDetailsUseCase(packageId);
      package.value = result;
      unawaited(fetchPosDiscounts(refresh: true));
    } on AppException catch (e) {
      errorMessage.value = e.message;
    } catch (e) {
      errorMessage.value = 'تعذر استرجاع تفاصيل الباقة: $e';
    } finally {
      if (showSkeleton) isLoading.value = false;
    }
  }

  /// تحديث التفاصيل
  Future<void> refreshDetails() async {
    final pkg = package.value;
    if (pkg != null) {
      await fetchDetails(pkg.packageId, showSkeleton: false);
    }
  }

  @override
  void onClose() {
    _searchTimer?.cancel();
    posDiscountSearchController.dispose();
    _requestRevision++;
    super.onClose();
  }

  void changeDetailsTab(int index) => selectedDetailsTab.value = index;

  void changeActivationFilter(int index) {
    if (selectedActivationFilter.value == index) return;
    selectedActivationFilter.value = index;
    unawaited(fetchPosDiscounts(refresh: true));
  }

  void changeValidityFilter(int index) {
    if (selectedValidityFilter.value == index) return;
    selectedValidityFilter.value = index;
    unawaited(fetchPosDiscounts(refresh: true));
  }

  void onPosDiscountSearchChanged(String value) {
    _searchTimer?.cancel();
    _searchTimer = Timer(
      const Duration(milliseconds: 350),
      () => unawaited(fetchPosDiscounts(refresh: true)),
    );
  }

  Future<void> fetchPosDiscounts({bool refresh = false}) async {
    final current = package.value;
    if (current == null) return;
    if (!refresh &&
        (isLoadingPosDiscounts.value ||
            isLoadingMorePosDiscounts.value ||
            !hasMorePosDiscounts)) {
      return;
    }
    final revision = refresh ? ++_requestRevision : _requestRevision;
    if (refresh) {
      isLoadingPosDiscounts.value = true;
      posDiscounts.clear();
      posDiscountsNextCursor.value = null;
      posDiscountsError.value = null;
    } else {
      isLoadingMorePosDiscounts.value = true;
      posDiscountsError.value = null;
    }
    try {
      final result = await getPackagePosDiscountsUseCase(
        networkId: current.networkId,
        packageId: current.packageId,
        search: posDiscountSearchController.text.trim().isEmpty
            ? null
            : posDiscountSearchController.text.trim(),
        status: activationStatus,
        validityState: validityStateFilter,
        cursor: refresh ? null : posDiscountsNextCursor.value,
      );
      if (revision != _requestRevision) return;
      if (refresh) {
        posDiscounts.assignAll(result.items);
      } else {
        posDiscounts.addAll(result.items);
      }
      posDiscountsNextCursor.value = result.nextCursor;
    } on AppException catch (error) {
      if (revision == _requestRevision) posDiscountsError.value = error.message;
    } catch (error) {
      if (revision == _requestRevision) {
        posDiscountsError.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل اتفاقيات الخصم.',
        );
      }
    } finally {
      if (revision == _requestRevision) {
        isLoadingPosDiscounts.value = false;
        isLoadingMorePosDiscounts.value = false;
      }
    }
  }

  Future<void> loadMorePosDiscounts() => fetchPosDiscounts();

  /// تبديل حالة تفعيل الباقة
  Future<void> toggleStatus() async {
    final current = package.value;
    if (current == null ||
        !canEditPackage ||
        isTogglingStatus.value ||
        isDeleting.value ||
        isClosed) {
      return;
    }

    PackageEntity? updated;
    try {
      isTogglingStatus.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جاري تحديث حالة الباقة...',
      );
      updated = await togglePackageStatusUseCase(current.packageId);
      if (isClosed) return;

      package.value = updated;
      if (Get.isRegistered<PackageCatalogController>()) {
        final catalog = Get.find<PackageCatalogController>();
        final index = catalog.packages.indexWhere(
          (item) => item.packageId == updated!.packageId,
        );
        if (index != -1) catalog.packages[index] = updated;
      }
    } on AppException catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر تعديل الحالة',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر تعديل الحالة',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تعذر تحديث حالة الباقة.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (!isClosed) isTogglingStatus.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }

    if (updated == null || isClosed) return;
    try {
      await CustomAnimationOverlay.showSuccess(
        message: updated.isActive
            ? 'تم تفعيل باقة "${updated.packageName}" بنجاح'
            : 'تم تعطيل باقة "${updated.packageName}" بنجاح',
      );
    } catch (_) {
      CustomSnackbar.show(
        title: 'تم تحديث الباقة',
        message: 'تم حفظ الحالة الجديدة، لكن تعذر عرض حركة النجاح.',
        type: SnackType.info,
      );
    }
  }

  Future<void> deletePackage() async {
    final current = package.value;
    if (current == null ||
        !canDeletePackage ||
        isDeleting.value ||
        isTogglingStatus.value ||
        isClosed) {
      return;
    }

    var deleted = false;
    try {
      isDeleting.value = true;
      await CustomAnimationOverlay.showLoading(message: 'جاري حذف الباقة...');
      deleted = await deletePackageUseCase(current.packageId);
      if (isClosed) return;

      if (deleted && Get.isRegistered<PackageCatalogController>()) {
        Get.find<PackageCatalogController>().packages.removeWhere(
          (item) => item.packageId == current.packageId,
        );
      }
    } on AppException catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر حذف الباقة',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر حذف الباقة',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تعذر حذف الباقة المحددة.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (!isClosed) isDeleting.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }

    if (isClosed) return;
    if (!deleted) {
      CustomSnackbar.show(
        title: 'لم يتم حذف الباقة',
        message: 'لم يؤكد الخادم حذف الباقة المحددة.',
        type: SnackType.warning,
      );
      return;
    }

    try {
      await CustomAnimationOverlay.showSuccess(
        message: 'تم حذف باقة "${current.packageName}" بنجاح.',
      );
    } catch (_) {
      CustomSnackbar.show(
        title: 'تم حذف الباقة',
        message: 'تم الحذف، لكن تعذر عرض حركة النجاح.',
        type: SnackType.info,
      );
    }

    if (!isClosed) Get.back<void>();
  }

  void navigateToEdit() {
    final current = package.value;
    if (current == null) return;
    Get.toNamed<void>(AppRoutes.packageForm, arguments: current);
  }
}
