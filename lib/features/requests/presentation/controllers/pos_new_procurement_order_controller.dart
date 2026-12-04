import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/services/request_status_change_notifier.dart';
import 'package:netsales/core/enums/sale_type.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/services/workspace_service.dart';
import 'package:netsales/core/utils/form_validators.dart';
import 'package:netsales/core/utils/voucher_sheet_calculator.dart';
import 'package:netsales/core/utils/idempotency_helper.dart';
import 'package:netsales/features/catalog/domain/entities/effective_package_discount_entity.dart';
import 'package:netsales/features/catalog/domain/entities/package_entity.dart';
import 'package:netsales/features/catalog/domain/usecases/get_effective_package_discounts_for_pos_use_case.dart';
import 'package:netsales/features/catalog/domain/usecases/get_packages_use_case.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/domain/usecases/get_pos_page_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_pos_details_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_pos_networks_list_use_case.dart';
import 'package:netsales/features/requests/domain/entities/package_price_change_entity.dart';
import 'package:netsales/features/requests/domain/entities/procurement_cart_line_entity.dart';
import 'package:netsales/features/requests/domain/entities/request_entity.dart';
import 'package:netsales/features/requests/domain/services/procurement_estimate_calculator.dart';
import 'package:netsales/features/requests/domain/usecases/create_request_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/get_request_details_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/update_request_use_case.dart';
import 'package:netsales/features/requests/presentation/widgets/procurement_action_dialogs.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// Owns the POS procurement form, catalogue, signed pricing snapshots and submission lifecycle.
class PosNewProcurementOrderController extends GetxController {
  final CreateRequestUseCase createRequestUseCase;
  final UpdateRequestUseCase? updateRequestUseCase;
  final GetRequestDetailsUseCase? getRequestDetailsUseCase;
  final GetPosPageUseCase? getPosPageUseCase;
  final GetPosDetailsUseCase? getPosDetailsUseCase;
  final GetPosNetworksListUseCase? getPosNetworksListUseCase;
  final GetPackagesUseCase? getPackagesUseCase;
  final GetEffectivePackageDiscountsForPosUseCase?
  getEffectivePackageDiscountsForPosUseCase;
  final ProcurementEstimateCalculator procurementEstimateCalculator;

  PosNewProcurementOrderController({
    required this.createRequestUseCase,
    this.updateRequestUseCase,
    this.getRequestDetailsUseCase,
    this.getPosPageUseCase,
    this.getPosDetailsUseCase,
    this.getPosNetworksListUseCase,
    this.getPackagesUseCase,
    this.getEffectivePackageDiscountsForPosUseCase,
    this.procurementEstimateCalculator = const ProcurementEstimateCalculator(),
  });

  bool get canEditOrder =>
      PermissionService.to.can(AppPermissions.requestsEdit);

  /// حالة وضع التعديل (Edit Mode)
  final isEditing = false.obs;
  final editingRequestId = RxnInt();

  // Guided procurement flow: build the request, then review and submit it.
  final currentOrderStep = 0.obs;

  void continueToOrderReview() {
    if (procurementCart.isEmpty) {
      CustomSnackbar.show(
        title: 'الطلب غير مكتمل',
        message: 'أضف باقة واحدة على الأقل قبل الانتقال إلى المراجعة.',
        type: SnackType.warning,
      );
      return;
    }
    currentOrderStep.value = 1;
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void returnToOrderItems() {
    currentOrderStep.value = 0;
    FocusManager.instance.primaryFocus?.unfocus();
  }

  // State: معالج إنشاء طلب جديد (Wizard Form)
  final formKey = GlobalKey<FormState>();
  final myPosList = <PosEntity>[].obs;
  final myPosPickerResults = <PosEntity>[].obs;
  final selectedPosId = RxnInt();
  final isLoadingMyPos = false.obs;
  final isLoadingMoreMyPos = false.obs;
  final posPickerErrorMessage = RxnString();
  final hasMoreMyPos = false.obs;
  final myPosCursor = RxnString();
  final posSearchQuery = ''.obs;
  int _myPosRevision = 0;

  RequestEntity? raw = Get.arguments as RequestEntity?;

  /// عنوان الشاشة المنسق بحسب وضع الإنشاء أو التعديل
  String get screenTitle => isEditing.value
      ? 'تعديل #${raw?.requestUuid ?? editingRequestId.value}'
      : 'طلب توريد جديد';

  /// نقطة البيع النشطة المحددة حالياً
  PosEntity? get activePos =>
      myPosList.firstWhereOrNull((p) => p.posId == selectedPosId.value);

  final linkedNetworks = <NetworkPosLinkEntity>[].obs;
  final linkedNetworkPickerResults = <NetworkPosLinkEntity>[].obs;
  final selectedNetworkId = RxnInt();
  final isLoadingNetworks = false.obs;
  final isLoadingMoreLinkedNetworks = false.obs;
  final networkPickerErrorMessage = RxnString();
  final hasMoreLinkedNetworks = false.obs;
  final linkedNetworksCursor = RxnString();
  final networkSearchQuery = ''.obs;
  int _linkedNetworksRevision = 0;
  bool _skipNextNetworkSearch = false;
  Worker? _posSearchWorker;
  Worker? _networkSearchWorker;
  Worker? _packageSearchWorker;
  Worker? _saleTypeWorker;

  /// الشبكة المورّدة النشطة المحددة حالياً
  NetworkPosLinkEntity? get activeNetworkLink => linkedNetworks
      .firstWhereOrNull((link) => link.networkId == selectedNetworkId.value);

  /// يحدد بطاقة السياق المفتوحة حالياً لمنع تكدس خيارات الشبكة ونقطة البيع.
  final expandedProcurementContext = ''.obs;

  void togglePosContextExpansion() {
    if (isEditing.value) return;
    expandedProcurementContext.value = expandedProcurementContext.value == 'pos'
        ? ''
        : 'pos';
  }

  void toggleNetworkContextExpansion() {
    if (isEditing.value) return;
    expandedProcurementContext.value =
        expandedProcurementContext.value == 'network' ? '' : 'network';
  }

  final availablePackages = <PackageEntity>[].obs;
  final selectedPackage = Rxn<PackageEntity>();
  final selectedPackageId = RxnInt();
  final isLoadingPackages = false.obs;
  final isLoadingMorePackages = false.obs;
  final packageSearchController = TextEditingController();
  final packageSearchQuery = ''.obs;
  final packageNextCursor = RxnString();
  final packageErrorMessage = RxnString();
  final packageLoadMoreErrorMessage = RxnString();
  int _lifecycleRevision = 0;
  int _packageRevision = 0;
  bool _suppressPackageSearchListener = false;
  bool _hasCatalogPackages = false;

  /// True once the unfiltered catalogue has confirmed at least one package.
  /// Search visibility must not depend on the current filtered result set.
  bool get hasCatalogPackages => _hasCatalogPackages;

  final effectiveDiscountsByPackageId =
      <int, EffectivePackageDiscountEntity>{}.obs;
  final isLoadingPackageDiscounts = false.obs;
  final packageDiscountError = RxnString();
  int _packageDiscountRevision = 0;
  final isRefreshingCartPricing = false.obs;
  final cartPricingRefreshError = RxnString();
  int _cartPricingRefreshRevision = 0;

  EffectivePackageDiscountEntity? discountForPackage(int packageId) =>
      effectiveDiscountsByPackageId[packageId];

  final procurementCart = <ProcurementCartLineEntity>[].obs;
  final Map<int, TextEditingController> _packageQuantityControllers = {};

  TextEditingController quantityControllerForPackage(int packageId) =>
      _packageQuantityControllers.putIfAbsent(
        packageId,
        TextEditingController.new,
      );

  bool get hasCartItems => procurementCart.isNotEmpty;

  bool get hasCurrentProcurementSnapshots => procurementEstimateCalculator
      .hasCurrentSnapshots(procurementCart.map((line) => line.package));

  int? estimatedLineTotalMinor(PackageEntity package, int quantity) =>
      procurementEstimateCalculator.calculateLineTotalMinor(
        package,
        quantity,
        selectedSaleType.value,
      );

  (int, int, int)? get estimatedProcurementTotalsMinor =>
      procurementEstimateCalculator.calculateCartTotalsMinor(
        procurementCart,
        selectedSaleType.value,
      );

  /// هل تتوفر تقديرات مالية صالحة لسلة الطلب؟
  bool get hasEstimate => estimatedProcurementTotalsMinor != null;

  /// هل تحتاج أسعار السلة إلى تحديث التعرفة؟
  bool get needsPricingRefresh =>
      hasCartItems && !hasCurrentProcurementSnapshots;

  /// عدد الباقات المختلفة المختارة في السلة
  int get cartPackagesCount => procurementCart.length;

  /// إجمالي عدد الكروت في سلة الطلب الحالية
  int get checkoutTotalVouchers =>
      procurementCart.fold<int>(0, (sum, line) => sum + line.voucherCount);

  /// رمز العملة الثابت المعروض في Checkout
  String get checkoutCurrency => 'ر.ي';

  /// إجمالي الطلب الإجمالي قبل الخصم لشريط إتمام الطلب
  double get checkoutGrossAmount {
    final estimate = estimatedProcurementTotalsMinor;
    return estimate != null ? estimate.$1 / 100.0 : 0.0;
  }

  /// إجمالي خصم الطلب لشريط إتمام الطلب
  double get checkoutDiscountAmount {
    final estimate = estimatedProcurementTotalsMinor;
    return estimate != null ? estimate.$2 / 100.0 : 0.0;
  }

  /// صافي الطلب التقديري لشريط إتمام الطلب
  double get checkoutNetAmount {
    final estimate = estimatedProcurementTotalsMinor;
    return estimate != null ? estimate.$3 / 100.0 : 0.0;
  }

  /// فهرس محدد نوع البيع (0: نقدي، 1: آجل)
  int get selectedSaleTypeIndex =>
      selectedSaleType.value == SaleType.cash ? 0 : 1;

  /// تعيين نوع البيع عبر الفهرس
  void setSaleTypeIndex(int index) {
    selectedSaleType.value = index == 0 ? SaleType.cash : SaleType.credit;
  }

  bool get canSubmitOrder =>
      hasCartItems && !isRefreshingCartPricing.value && !isSubmitting.value;

  void _setSelectedNetworkId(int? value) {
    selectedNetworkId.value = value;
  }

  void _setSelectedPackage(PackageEntity? value) {
    selectedPackage.value = value;
    selectedPackageId.value = value?.packageId;
  }

  bool get isSelectedPackageInCart {
    final packageId = selectedPackage.value?.packageId;
    return packageId != null &&
        procurementCart.any((line) => line.package.packageId == packageId);
  }

  /// حقل الإدخال بوحدة الكروت المباشرة؛ يحول إلى كروت ويرسل كـ voucher_count إلى Laravel.
  final quantityController = TextEditingController();
  final quantityInput = ''.obs;
  final notesController = TextEditingController();
  final selectedSaleType = SaleType.cash.obs;
  final isSubmitting = false.obs;

  String? _pendingCreatePayloadSignature;
  String? _pendingCreateIdempotencyKey;

  String _resolveCreateIdempotencyKey(Map<String, dynamic> payload) {
    final signature = jsonEncode(payload);
    if (_pendingCreatePayloadSignature != signature ||
        _pendingCreateIdempotencyKey == null) {
      _pendingCreatePayloadSignature = signature;
      _pendingCreateIdempotencyKey = IdempotencyHelper.forVoucherRequest(
        selectedNetworkId.value,
      );
    }
    return _pendingCreateIdempotencyKey!;
  }

  void _clearPendingCreateIdempotencyKey() {
    _pendingCreatePayloadSignature = null;
    _pendingCreateIdempotencyKey = null;
  }

  /// التحقق من صلاحيات طلبات التوريد لنقطة البيع
  bool get canCreateOrder =>
      PermissionService.to.can(AppPermissions.requestsCreate);
  bool get canCancelOrder =>
      PermissionService.to.can(AppPermissions.requestsCancel);

  /// سعة الورقة الواحدة للباقة المحددة حالياً.
  int get currentSheetSize => selectedPackage.value?.packageVoucherCount ?? 0;

  /// عدد الكروت المدخل مباشرة.
  int get requestedVoucherCount {
    final count = int.tryParse(quantityInput.value.trim());
    if (count == null || count <= 0) {
      return 0;
    }
    return count;
  }

  /// التحقق من صحة عدد الكروت المدخل بالاعتماد على FormValidators
  String? validateVoucherQuantity(String? value) {
    final formatError = FormValidators.positiveIntegerValidator(
      fieldName: 'عدد الكروت',
      min: 1,
    )(value);
    if (formatError != null) return formatError;

    final package = selectedPackage.value;
    if (package == null) {
      return 'اختر الباقة أولاً لتحديد الطلب.';
    }

    if (package.packageVoucherCount <= 0) {
      return 'سعة الورقة لهذه الباقة غير صالحة. راجع بيانات الباقة لدى الشبكة.';
    }

    return null;
  }

  /// التعيين المباشر لعدد الكروت
  void setVoucherCount(int count) {
    final safeCount = count < 0 ? 0 : count;
    final text = safeCount == 0 ? '' : safeCount.toString();
    quantityController.text = text;
    quantityController.selection = TextSelection.collapsed(
      offset: quantityController.text.length,
    );
    quantityInput.value = text;
  }

  /// الإدخال التراكمي لعدد الكروت (Additive Tapping)
  void addVoucherQuantity(int additionalCount) {
    if (additionalCount <= 0) return;
    final current = requestedVoucherCount;
    setVoucherCount(current + additionalCount);
  }

  /// زيادة ورقة واحدة كاملة وفق سعة الباقة المحددة
  void stepUpSheet() {
    final sheetSize = currentSheetSize;
    if (sheetSize <= 0) {
      addVoucherQuantity(1);
      return;
    }
    addVoucherQuantity(sheetSize);
  }

  /// إنقاص ورقة واحدة كاملة مع حماية من الأرقام السالبة (Zero Clamp)
  void stepDownSheet() {
    final sheetSize = currentSheetSize;
    final current = requestedVoucherCount;
    if (current <= 0) return;

    final decrement = sheetSize > 0 ? sheetSize : 1;
    final target = current - decrement;
    setVoucherCount(target > 0 ? target : 0);
  }

  /// تصفير كمية الكروت بنقرة واحدة
  void clearVoucherQuantity() {
    setVoucherCount(0);
  }

  /// تعيين كمية مبدئية لورقة واحدة عند اختيار الباقة إن كان الحقل فارغاً
  void setDefaultSheetIfEmpty() {
    if (quantityInput.value.trim().isEmpty || requestedVoucherCount == 0) {
      final sheetSize = currentSheetSize;
      if (sheetSize > 0) {
        setVoucherCount(sheetSize);
      }
    }
  }

  @override
  void onInit() {
    super.onInit();

    packageSearchController.addListener(() {
      if (!_suppressPackageSearchListener) {
        packageSearchQuery.value = packageSearchController.text.trim();
      }
    });
    quantityController.addListener(() {
      quantityInput.value = quantityController.text;
    });

    _posSearchWorker = debounce(
      posSearchQuery,
      (_) => loadMyPos(preserveSelection: true),
      time: const Duration(milliseconds: 350),
    );
    _networkSearchWorker = debounce(
      networkSearchQuery,
      (_) {
        if (_skipNextNetworkSearch) {
          _skipNextNetworkSearch = false;
          return;
        }
        final posId = selectedPosId.value;
        if (posId != null && !isEditing.value) {
          loadLinkedNetworks(posId, preserveSelection: true);
        }
      },
      time: const Duration(milliseconds: 350),
    );
    _packageSearchWorker = debounce(
      packageSearchQuery,
      (_) => _refreshPackageSearchResults(),
      time: const Duration(milliseconds: 350),
    );

    // POS checkout estimates use cached tariff values; snapshot expiry only gates submission.
    _saleTypeWorker = ever(
      selectedSaleType,
      (_) => _refreshProcurementPresentation(),
    );

    _initializeForm();
  }

  @override
  void onClose() {
    _posSearchWorker?.dispose();
    _networkSearchWorker?.dispose();
    _packageSearchWorker?.dispose();
    _saleTypeWorker?.dispose();
    packageSearchController.dispose();
    quantityController.dispose();
    notesController.dispose();
    for (final controller in _packageQuantityControllers.values) {
      controller.dispose();
    }
    _lifecycleRevision++;
    _myPosRevision++;
    _linkedNetworksRevision++;
    _packageRevision++;
    _packageDiscountRevision++;
    _cartPricingRefreshRevision++;
    isRefreshingCartPricing.value = false;
    isLoadingPackages.value = false;
    isLoadingMorePackages.value = false;
    isLoadingPackageDiscounts.value = false;
    isLoadingMyPos.value = false;
    isLoadingMoreMyPos.value = false;
    isLoadingNetworks.value = false;
    isLoadingMoreLinkedNetworks.value = false;
    super.onClose();
  }

  /// جلب وتحديد نقطة البيع النشطة التابعة للمستخدم الحالي
  Future<void> loadMyPos({
    int? preferredPosId,
    int? preferredNetworkId,
    bool preserveSelection = false,
    bool loadMore = false,
  }) async {
    final useCase = getPosPageUseCase;
    if (useCase == null) return;
    if (loadMore &&
        (!hasMoreMyPos.value ||
            isLoadingMyPos.value ||
            isLoadingMoreMyPos.value)) {
      return;
    }

    final revision = ++_myPosRevision;
    final previousSelection = activePos;
    final savedPosId = Get.isRegistered<WorkspaceService>()
        ? WorkspaceService.to.savedActivePosId
        : null;
    final requestedPosId =
        preferredPosId ?? selectedPosId.value ?? savedPosId;
    if (!loadMore) posPickerErrorMessage.value = null;
    if (loadMore) {
      isLoadingMoreMyPos.value = true;
    } else {
      isLoadingMyPos.value = true;
      myPosCursor.value = null;
      hasMoreMyPos.value = false;
      myPosPickerResults.clear();
    }

    try {
      final paginated = await useCase(
        search: posSearchQuery.value.trim().isEmpty
            ? null
            : posSearchQuery.value.trim(),
        cursor: loadMore ? myPosCursor.value : null,
        perPage: 20,
      );
      if (revision != _myPosRevision || isClosed) return;

      if (!loadMore) {
        myPosPickerResults.assignAll(paginated.items);
        myPosList.assignAll(paginated.items);
        if (preserveSelection &&
            previousSelection != null &&
            !myPosList.any((pos) => pos.posId == previousSelection.posId)) {
          myPosList.insert(0, previousSelection);
        }
      } else {
        final knownPosIds = myPosList.map((pos) => pos.posId).toSet();
        final knownPickerPosIds =
            myPosPickerResults.map((pos) => pos.posId).toSet();
        for (final pos in paginated.items) {
          if (knownPosIds.add(pos.posId)) myPosList.add(pos);
          if (knownPickerPosIds.add(pos.posId)) myPosPickerResults.add(pos);
        }
      }
      myPosCursor.value = paginated.nextCursor;
      hasMoreMyPos.value = paginated.hasMore;

      PosEntity? selectedPosition = requestedPosId == null
          ? null
          : myPosList.firstWhereOrNull(
              (pos) => pos.posId == requestedPosId,
            );
      if (selectedPosition == null &&
          requestedPosId != null &&
          getPosDetailsUseCase != null) {
        try {
          selectedPosition = await getPosDetailsUseCase!(requestedPosId);
          if (revision != _myPosRevision || isClosed) return;
          if (!myPosList.any((pos) => pos.posId == selectedPosition!.posId)) {
            myPosList.insert(0, selectedPosition);
          }
        } catch (_) {
          // A stale or unauthorized saved POS is discarded below.
        }
      }

      selectedPosition ??= myPosList.firstOrNull;
      final previousPosId = selectedPosId.value;
      selectedPosId.value = selectedPosition?.posId;

      if (selectedPosition == null) {
        _setSelectedNetworkId(null);
        _setSelectedPackage(null);
        linkedNetworks.clear();
        availablePackages.clear();
        _hasCatalogPackages = false;
      } else if (previousPosId != selectedPosition.posId ||
          selectedNetworkId.value == null) {
        await loadLinkedNetworks(
          selectedPosition.posId,
          preferredNetworkId: preferredNetworkId,
        );
        if (preferredNetworkId != null &&
            linkedNetworks.any(
              (link) => link.networkId == preferredNetworkId,
            )) {
          selectedNetworkId.value = preferredNetworkId;
        } else if (selectedNetworkId.value == null) {
          selectedNetworkId.value = linkedNetworks.firstOrNull?.networkId;
        }
      }
    } catch (error) {
      if (revision != _myPosRevision || isClosed) return;
      posPickerErrorMessage.value = AppException.sanitizeMessage(error);
      if (!loadMore) myPosPickerResults.clear();
      if (!loadMore && !preserveSelection) {
        myPosList.clear();
        selectedPosId.value = null;
      }
      CustomSnackbar.show(
        title: 'تعذر تحميل نقاط البيع',
        message: AppException.sanitizeMessage(error),
        type: SnackType.error,
      );
    } finally {
      if (revision == _myPosRevision && !isClosed) {
        isLoadingMyPos.value = false;
        isLoadingMoreMyPos.value = false;
      }
    }
  }

  void onPosSearchChanged(String value) {
    posSearchQuery.value = value.trim();
  }

  Future<void> loadMoreMyPos() async {
    await loadMyPos(preserveSelection: true, loadMore: true);
  }

  /// تغيير نقطة البيع النشطة صراحة من واجهة طلب التوريد
  Future<void> onPosSelected(int posId) async {
    if (isEditing.value) return;
    if (selectedPosId.value == posId) return;

    final isAuthorized = myPosList.any((p) => p.posId == posId);
    if (!isAuthorized) return;

    _myPosRevision++;
    isLoadingMyPos.value = false;
    isLoadingMoreMyPos.value = false;
    selectedPosId.value = posId;
    if (networkSearchQuery.value.isNotEmpty) {
      _skipNextNetworkSearch = true;
      networkSearchQuery.value = '';
    }
    linkedNetworksCursor.value = null;
    hasMoreLinkedNetworks.value = false;
    linkedNetworkPickerResults.clear();
    expandedProcurementContext.value = '';
    await WorkspaceService.to.saveActivePosId(posId);

    // تصفير بيانات وسلة وسياق الشبكات والباقات والخصومات السابقة كلياً
    clearProcurementCart();
    _setSelectedPackage(null);
    _setSelectedNetworkId(null);
    effectiveDiscountsByPackageId.clear();
    packageDiscountError.value = null;
    linkedNetworks.clear();
    availablePackages.clear();
    _hasCatalogPackages = false;

    await loadLinkedNetworks(posId);
  }

  /// جلب قائمة الشبكات الموردة المرتبطة بنقطة البيع المحددة
  Future<void> loadLinkedNetworks(
    int posId, {
    int? preferredNetworkId,
    bool preserveSelection = false,
    bool loadMore = false,
  }) async {
    final useCase = getPosNetworksListUseCase;
    if (useCase == null) return;
    if (loadMore &&
        (!hasMoreLinkedNetworks.value ||
            isLoadingNetworks.value ||
            isLoadingMoreLinkedNetworks.value)) {
      return;
    }

    final revision = ++_linkedNetworksRevision;
    final requestedQuery = networkSearchQuery.value.trim();
    if (!loadMore) networkPickerErrorMessage.value = null;
    final previouslySelectedLink = linkedNetworks.firstWhereOrNull(
      (link) => link.networkId == selectedNetworkId.value,
    );
    if (loadMore) {
      isLoadingMoreLinkedNetworks.value = true;
    } else {
      isLoadingNetworks.value = true;
      if (!preserveSelection) {
        _setSelectedNetworkId(null);
        _setSelectedPackage(null);
        linkedNetworks.clear();
        availablePackages.clear();
        _hasCatalogPackages = false;
      }
      linkedNetworksCursor.value = null;
      hasMoreLinkedNetworks.value = false;
      linkedNetworkPickerResults.clear();
    }

    try {
      final paginated = await useCase(
        posId: posId,
        status: true,
        search: requestedQuery.isEmpty ? null : requestedQuery,
        cursor: loadMore ? linkedNetworksCursor.value : null,
        perPage: 20,
      );
      if (revision != _linkedNetworksRevision ||
          selectedPosId.value != posId ||
          isClosed) {
        return;
      }

      if (!loadMore) {
        linkedNetworkPickerResults.assignAll(paginated.items);
        linkedNetworks.clear();
        if (preserveSelection && previouslySelectedLink != null) {
          linkedNetworks.add(previouslySelectedLink);
        }
      } else {
        final knownPickerIds =
            linkedNetworkPickerResults.map((link) => link.networkPosId).toSet();
        for (final link in paginated.items) {
          if (knownPickerIds.add(link.networkPosId)) {
            linkedNetworkPickerResults.add(link);
          }
        }
      }
      for (final link in paginated.items) {
        final existingIndex = linkedNetworks.indexWhere(
          (existing) => existing.networkPosId == link.networkPosId,
        );
        if (existingIndex < 0) {
          linkedNetworks.add(link);
        } else {
          linkedNetworks[existingIndex] = link;
        }
      }
      linkedNetworksCursor.value = paginated.nextCursor;
      hasMoreLinkedNetworks.value = paginated.hasMore;

      final selectedId = selectedNetworkId.value;
      final selectedStillPresent = selectedId != null &&
          linkedNetworks.any((link) => link.networkId == selectedId);
      final preferredLink = preferredNetworkId == null
          ? null
          : linkedNetworks.firstWhereOrNull(
              (link) => link.networkId == preferredNetworkId,
            );
      final selectedLink = preferredLink ??
          (selectedStillPresent
              ? linkedNetworks.firstWhereOrNull(
                  (link) => link.networkId == selectedId,
                )
              : linkedNetworks.firstOrNull);

      if (selectedLink != null &&
          (selectedNetworkId.value != selectedLink.networkId ||
              !preserveSelection)) {
        _setSelectedNetworkId(selectedLink.networkId);
        await loadNetworkPackages(selectedLink.networkId);
      }
    } catch (error) {
      if (revision != _linkedNetworksRevision || isClosed) return;
      networkPickerErrorMessage.value = AppException.sanitizeMessage(error);
      if (!loadMore) linkedNetworkPickerResults.clear();
      if (!loadMore && !preserveSelection) {
        linkedNetworks.clear();
        linkedNetworksCursor.value = null;
        hasMoreLinkedNetworks.value = false;
        availablePackages.clear();
        _setSelectedNetworkId(null);
        _setSelectedPackage(null);
      }
      CustomSnackbar.show(
        title: 'تعذر تحميل الشبكات',
        message: AppException.sanitizeMessage(error),
        type: SnackType.error,
      );
    } finally {
      if (revision == _linkedNetworksRevision && !isClosed) {
        isLoadingNetworks.value = false;
        isLoadingMoreLinkedNetworks.value = false;
      }
    }
  }

  void onNetworkSearchChanged(String value) {
    networkSearchQuery.value = value.trim();
  }

  void clearNetworkSearch() {
    networkSearchQuery.value = '';
    final posId = selectedPosId.value;
    if (posId != null) loadLinkedNetworks(posId, preserveSelection: true);
  }

  Future<void> loadMoreLinkedNetworks() async {
    final posId = selectedPosId.value;
    if (posId != null) {
      await loadLinkedNetworks(posId, preserveSelection: true, loadMore: true);
    }
  }

  /// جلب أول صفحة من كتالوج الشبكة مع بحث خادمي وحماية من الاستجابات القديمة.
  Future<void> loadNetworkPackages(int networkId) async {
    final lifecycleRevision = _lifecycleRevision;
    _suppressPackageSearchListener = true;
    packageSearchController.clear();
    packageSearchQuery.value = '';
    _suppressPackageSearchListener = false;
    packageNextCursor.value = null;
    packageLoadMoreErrorMessage.value = null;
    await _fetchNetworkPackages(networkId, reset: true);
    if (lifecycleRevision != _lifecycleRevision) return;
    await loadEffectivePackageDiscounts();
  }

  Future<List<PackagePriceChangeEntity>> refreshNetworkPackages() async {
    final networkId = selectedNetworkId.value;
    if (networkId == null) return const [];

    final cartLines = procurementCart.toList(growable: false);
    if (cartLines.isEmpty) {
      await _fetchNetworkPackages(networkId, reset: true);
      return const [];
    }

    final posId = selectedPosId.value;
    final useCase = getPackagesUseCase;
    if (posId == null || useCase == null || isRefreshingCartPricing.value) {
      return const [];
    }

    final revision = ++_cartPricingRefreshRevision;
    final packageIds = cartLines
        .map((line) => line.package.packageId)
        .toSet()
        .toList(growable: false);
    final refreshedPackages = <int, PackageEntity>{};

    isRefreshingCartPricing.value = true;
    cartPricingRefreshError.value = null;

    // تسجيل الأسعار السابقة للباقات لمقارنة أي تغير سعري يطرأ بعد التحديث
    final oldLinePrices =
        <int, ({int baseMinor, int discountBp, int lineTotalMinor})>{};
    for (final line in cartLines) {
      final oldBase = line.package.procurementBaseUnitPriceMinor ?? 0;
      final oldDiscount = selectedSaleType.value == SaleType.cash
          ? (line.package.procurementCashDiscountBasisPoints ?? 0)
          : (line.package.procurementCreditDiscountBasisPoints ?? 0);
      final oldTotal =
          estimatedLineTotalMinor(line.package, line.voucherCount) ?? 0;
      oldLinePrices[line.package.packageId] = (
        baseMinor: oldBase,
        discountBp: oldDiscount,
        lineTotalMinor: oldTotal,
      );
    }

    try {
      // The API caps an ID-filtered request at 50 packages. Keep large carts
      // bounded without downloading unrelated catalogue pages.
      for (var offset = 0; offset < packageIds.length; offset += 50) {
        final batch = packageIds.skip(offset).take(50).toList(growable: false);
        final result = await useCase(
          networkId: networkId,
          posId: posId,
          status: true,
          packageIds: batch,
          perPage: batch.length,
        );

        if (revision != _cartPricingRefreshRevision ||
            selectedNetworkId.value != networkId ||
            selectedPosId.value != posId) {
          return const [];
        }

        for (final package in result.items) {
          if (batch.contains(package.packageId) &&
              package.networkId == networkId) {
            refreshedPackages[package.packageId] = package;
          }
        }
      }

      if (refreshedPackages.length != packageIds.length ||
          packageIds.any((id) => !refreshedPackages.containsKey(id))) {
        throw const AppException(
          'لم تصل تعرفة حديثة لكل الباقات المختارة. تحقق من حالة الباقات ثم أعد المحاولة.',
        );
      }

      // Do not apply a response to a cart that the user changed while it was
      // in flight. The next refresh will use the latest cart contents.
      if (!_matchesCartSnapshot(cartLines)) return const [];

      final refreshedLines = cartLines
          .map((line) {
            final package = refreshedPackages[line.package.packageId]!;
            if (package.packageVoucherCount <= 0) {
              throw const AppException(
                'تعذر تحديث التعرفة بسبب سعة باقة غير صالحة.',
              );
            }

            return ProcurementCartLineEntity(
              package: package,
              voucherCount: line.voucherCount,
              sheets: VoucherSheetCalculator.breakdown(
                line.voucherCount,
                package.packageVoucherCount,
              ).totalSheetsFraction,
            );
          })
          .toList(growable: false);

      if (!procurementEstimateCalculator.hasCurrentSnapshots(
        refreshedLines.map((line) => line.package),
      )) {
        throw const AppException(
          'استلم التطبيق بيانات أسعار غير مكتملة أو منتهية. أعد تحديث التعرفة.',
        );
      }

      // فحص واكتشاف أي تعديل طرأ على أسعار الباقات أو نسب الخصم
      final priceChanges = <PackagePriceChangeEntity>[];
      for (final line in cartLines) {
        final newPkg = refreshedPackages[line.package.packageId]!;
        final old = oldLinePrices[line.package.packageId];
        if (old != null) {
          final newBase = newPkg.procurementBaseUnitPriceMinor ?? 0;
          final newDiscount = selectedSaleType.value == SaleType.cash
              ? (newPkg.procurementCashDiscountBasisPoints ?? 0)
              : (newPkg.procurementCreditDiscountBasisPoints ?? 0);
          final newTotal =
              procurementEstimateCalculator.calculateLineTotalMinor(
                newPkg,
                line.voucherCount,
                selectedSaleType.value,
              ) ??
              0;

          if (old.baseMinor != newBase || old.discountBp != newDiscount) {
            priceChanges.add(
              PackagePriceChangeEntity(
                package: newPkg,
                oldBaseUnitPriceMinor: old.baseMinor,
                newBaseUnitPriceMinor: newBase,
                oldDiscountBasisPoints: old.discountBp,
                newDiscountBasisPoints: newDiscount,
                oldLineTotalMinor: old.lineTotalMinor,
                newLineTotalMinor: newTotal,
              ),
            );
          }
        }
      }

      cartPricingRefreshError.value = null;
      procurementCart.assignAll(refreshedLines);
      final refreshedAvailablePackages = availablePackages
          .map((package) => refreshedPackages[package.packageId] ?? package)
          .toList(growable: false);
      availablePackages.assignAll(refreshedAvailablePackages);
      final selectedPackageIdValue = selectedPackageId.value;
      if (selectedPackageIdValue != null) {
        final refreshedSelectedPackage =
            refreshedPackages[selectedPackageIdValue];
        if (refreshedSelectedPackage != null) {
          _setSelectedPackage(refreshedSelectedPackage);
        }
      }
      effectiveDiscountsByPackageId.clear();

      _refreshProcurementPresentation();

      unawaited(loadEffectivePackageDiscounts());
      return priceChanges;
    } catch (error) {
      if (revision != _cartPricingRefreshRevision) return const [];
      cartPricingRefreshError.value = AppException.sanitizeMessage(
        error,
        fallback: 'لم نتمكن من جلب التعرفة الحالية للباقات المختارة.',
      );
      return const [];
    } finally {
      if (revision == _cartPricingRefreshRevision) {
        isRefreshingCartPricing.value = false;
      }
    }
  }

  bool _matchesCartSnapshot(List<ProcurementCartLineEntity> snapshot) {
    if (procurementCart.length != snapshot.length) return false;

    for (var index = 0; index < snapshot.length; index++) {
      final current = procurementCart[index];
      final previous = snapshot[index];
      if (current.package.packageId != previous.package.packageId ||
          current.voucherCount != previous.voucherCount) {
        return false;
      }
    }

    return true;
  }

  Future<void> _fetchNetworkPackages(
    int networkId, {
    required bool reset,
  }) async {
    if (getPackagesUseCase == null) return;
    final revision = reset ? ++_packageRevision : _packageRevision;
    if (reset) {
      isLoadingPackages.value = true;
      packageErrorMessage.value = null;
      packageLoadMoreErrorMessage.value = null;
      packageNextCursor.value = null;
    } else {
      if (isLoadingMorePackages.value ||
          isLoadingPackages.value ||
          packageNextCursor.value == null) {
        return;
      }
      isLoadingMorePackages.value = true;
    }

    final cursor = reset ? null : packageNextCursor.value;
    try {
      final paginated = await getPackagesUseCase!(
        networkId: networkId,
        posId: selectedPosId.value,
        status: true,
        search: packageSearchQuery.value.isEmpty
            ? null
            : packageSearchQuery.value,
        cursor: cursor,
        perPage: 20,
      );
      if (revision != _packageRevision ||
          selectedNetworkId.value != networkId) {
        return;
      }

      if (reset) {
        availablePackages.assignAll(paginated.items);
        if (packageSearchQuery.value.isEmpty) {
          _hasCatalogPackages = paginated.items.isNotEmpty;
        }
        packageNextCursor.value = paginated.nextCursor;
        // Cart quantities are independent from catalogue pagination and search.
        // Loading a catalogue page must never create or replace an order line.
      } else {
        final knownIds = availablePackages
            .map((item) => item.packageId)
            .toSet();
        availablePackages.addAll(
          paginated.items.where((item) => !knownIds.contains(item.packageId)),
        );
        packageNextCursor.value = paginated.nextCursor;
      }
    } catch (error) {
      if (revision != _packageRevision) return;
      final message = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل كتالوج الباقات.',
      );
      if (reset) {
        packageErrorMessage.value = message;
        availablePackages.clear();
        packageNextCursor.value = null;
      } else {
        packageLoadMoreErrorMessage.value = message;
      }
    } finally {
      if (revision == _packageRevision) {
        isLoadingPackages.value = false;
        isLoadingMorePackages.value = false;
        isLoadingNetworks.value = false;
      }
    }
  }

  void onPackageSearchChanged(String value) {
    packageSearchQuery.value = value.trim();
  }

  void clearPackageSearch() {
    _suppressPackageSearchListener = true;
    packageSearchController.clear();
    packageSearchQuery.value = '';
    _suppressPackageSearchListener = false;
    _refreshPackageSearchResults();
  }

  /// Search changes refresh the visible catalogue only; cart pricing refresh
  /// is an explicit action and must not be triggered by typing.
  void _refreshPackageSearchResults() {
    final networkId = selectedNetworkId.value;
    if (networkId != null &&
        (_hasCatalogPackages || availablePackages.isNotEmpty)) {
      _fetchNetworkPackages(networkId, reset: true);
    }
  }

  Future<void> loadMorePackages() async {
    final networkId = selectedNetworkId.value;
    if (networkId == null) return;
    await _fetchNetworkPackages(networkId, reset: false);
  }

  /// اختيار الشبكة الموردة وتحديث الباقات
  void onNetworkSelected(int networkId) {
    if (isEditing.value) return;
    _linkedNetworksRevision++;
    isLoadingNetworks.value = false;
    isLoadingMoreLinkedNetworks.value = false;
    expandedProcurementContext.value = '';
    _setSelectedNetworkId(networkId);
    clearProcurementCart();
    _setSelectedPackage(null);
    availablePackages.clear();
    _hasCatalogPackages = false;
    clearVoucherQuantity();
    loadNetworkPackages(networkId);
  }

  /// الكمية الحالية لباقة؛ السلة هي المصدر الوحيد للحقيقة.
  int cartQuantityForPackage(int packageId) {
    return procurementCart
            .firstWhereOrNull((line) => line.package.packageId == packageId)
            ?.voucherCount ??
        0;
  }

  /// يهيئ محرر الكمية دون التأثير على السلة حتى يضغط المستخدم «تطبيق».
  void preparePackageQuantityEdit(PackageEntity package, int currentCount) {
    _setSelectedPackage(package);
    setVoucherCount(currentCount);
  }

  /// يثبت كمية باقة مباشرة في السلة. الصفر يعني إزالة الباقة.
  void setPackageVoucherCount(PackageEntity package, int voucherCount) {
    if (package.networkId != selectedNetworkId.value) {
      CustomSnackbar.show(
        title: 'الباقة لا تتبع الشبكة المحددة',
        message: 'اختر باقة من كتالوج الشبكة الموردة الحالية.',
        type: SnackType.error,
      );
      return;
    }

    final safeCount = voucherCount.clamp(0, 1000000);
    final quantityController = quantityControllerForPackage(package.packageId);
    final quantityText = safeCount == 0 ? '' : '$safeCount';
    if (quantityController.text != quantityText) {
      quantityController.value = TextEditingValue(
        text: quantityText,
        selection: TextSelection.collapsed(offset: quantityText.length),
      );
    }
    final existingIndex = procurementCart.indexWhere(
      (line) => line.package.packageId == package.packageId,
    );
    final currentCount = existingIndex == -1
        ? 0
        : procurementCart[existingIndex].voucherCount;
    if (safeCount == currentCount) return;

    if (safeCount == 0) {
      if (existingIndex != -1) {
        procurementCart.removeAt(existingIndex);
        if (procurementCart.isEmpty) returnToOrderItems();
        _refreshProcurementPresentation();
      }
      return;
    }

    if (package.packageVoucherCount <= 0) {
      CustomSnackbar.show(
        title: 'سعة الباقة غير صالحة',
        message: 'بيانات سعة الباقة غير صالحة لدى الشبكة.',
        type: SnackType.error,
      );
      return;
    }

    final line = ProcurementCartLineEntity(
      package: package,
      sheets: VoucherSheetCalculator.breakdown(
        safeCount,
        package.packageVoucherCount,
      ).totalSheetsFraction,
      voucherCount: safeCount,
    );
    if (existingIndex == -1) {
      procurementCart.add(line);
    } else {
      procurementCart[existingIndex] = line;
    }
    _refreshProcurementPresentation();
  }

  /// التحكم السريع في الكمية من بطاقة الكتالوج أو بطاقة السلة.
  void adjustPackageQuantity(PackageEntity package, int delta) {
    if (delta == 0) return;
    setPackageVoucherCount(
      package,
      cartQuantityForPackage(package.packageId) + delta,
    );
  }

  /// Rebuilds reactive UI values without a network request.
  void _refreshProcurementPresentation() {
    procurementCart.refresh();
  }

  /// Loads every active custom discount for the current POS in one catalogue-level request.
  Future<void> loadEffectivePackageDiscounts() async {
    if (isClosed) return;
    final networkId = selectedNetworkId.value;
    final posId = selectedPosId.value;
    final useCase = getEffectivePackageDiscountsForPosUseCase;
    if (networkId == null || posId == null || useCase == null) {
      effectiveDiscountsByPackageId.clear();
      return;
    }

    final revision = ++_packageDiscountRevision;
    isLoadingPackageDiscounts.value = true;
    packageDiscountError.value = null;
    try {
      final discounts = await useCase(networkId: networkId, posId: posId);
      if (revision != _packageDiscountRevision ||
          selectedNetworkId.value != networkId ||
          selectedPosId.value != posId) {
        return;
      }
      effectiveDiscountsByPackageId.assignAll({
        for (final discount in discounts)
          if (discount.packageId != null) discount.packageId!: discount,
      });
      _refreshProcurementPresentation();
    } catch (error) {
      if (revision != _packageDiscountRevision) {
        return;
      }
      effectiveDiscountsByPackageId.clear();
      packageDiscountError.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل التعرفات الخاصة بنقطة البيع.',
      );
    } finally {
      if (revision == _packageDiscountRevision) {
        isLoadingPackageDiscounts.value = false;
      }
    }
  }

  void removeCartLine(int packageId) {
    final previousLength = procurementCart.length;
    procurementCart.removeWhere((line) => line.package.packageId == packageId);
    if (procurementCart.length == previousLength) return;

    if (procurementCart.isEmpty) returnToOrderItems();
    _refreshProcurementPresentation();
  }

  void clearProcurementCart() {
    _cartPricingRefreshRevision++;
    isRefreshingCartPricing.value = false;
    cartPricingRefreshError.value = null;
    procurementCart.clear();
    for (final controller in _packageQuantityControllers.values) {
      controller.clear();
    }
    _clearPendingCreateIdempotencyKey();
  }

  /// تعديل كمية بند موجود في السلة مباشرة دون فتح محرر منفصل.
  void adjustCartLine(int packageId, int delta) {
    final index = procurementCart.indexWhere(
      (line) => line.package.packageId == packageId,
    );
    if (index == -1 || delta == 0) return;
    final line = procurementCart[index];
    final nextCount = line.voucherCount + delta;
    if (nextCount <= 0) {
      removeCartLine(packageId);
      return;
    }
    final sheetSize = line.package.packageVoucherCount;
    if (sheetSize <= 0) return;
    procurementCart[index] = ProcurementCartLineEntity(
      package: line.package,
      sheets: nextCount / sheetSize,
      voucherCount: nextCount,
    );
    _refreshProcurementPresentation();
  }

  void adjustCartLineBySheet(int packageId, int direction) {
    final line = procurementCart.firstWhereOrNull(
      (item) => item.package.packageId == packageId,
    );
    if (line == null || direction == 0) return;
    adjustCartLine(packageId, line.package.packageVoucherCount * direction);
  }

  /// The POS tariff catalogue is loaded once per network/POS context.
  /// Selecting a package is a local presentation operation only.
  void onPackageSelected(PackageEntity package) {
    _setSelectedPackage(package);
    setDefaultSheetIfEmpty();
  }

  /// تهيئة نموذج طلب جديد
  void initNewOrderForm() {
    currentOrderStep.value = 0;
    isEditing.value = false;
    editingRequestId.value = null;
    clearProcurementCart();
    _setSelectedPackage(null);
    clearVoucherQuantity();
    notesController.clear();
    selectedSaleType.value = SaleType.cash;

    if (linkedNetworks.length == 1) {
      _setSelectedNetworkId(linkedNetworks.first.networkId);
      loadNetworkPackages(linkedNetworks.first.networkId);
    }
  }

  /// Initializes the form from route arguments or fetched request details; no list-controller state is shared.
  Future<void> _initializeForm() async {
    final lifecycleRevision = _lifecycleRevision;
    final rawArgs = Get.arguments;
    RequestEntity? request;
    if (rawArgs is RequestEntity) {
      request = rawArgs;
    } else if (rawArgs is int && getRequestDetailsUseCase != null) {
      try {
        request = await getRequestDetailsUseCase!(rawArgs);
      } catch (_) {
        request = null;
      }
    } else if (rawArgs is Map && rawArgs['request'] is RequestEntity) {
      request = rawArgs['request'] as RequestEntity;
    }

    if (request == null) {
      initNewOrderForm();
      await loadMyPos();
      return;
    }

    // If request items are missing or empty, fetch the authoritative request details
    if (request.items.isEmpty && getRequestDetailsUseCase != null) {
      try {
        final fullRequest = await getRequestDetailsUseCase!(request.requestId);
        if (fullRequest.items.isNotEmpty) {
          request = fullRequest;
        }
      } catch (_) {
        // Continue with available request data
      }
    }

    if (lifecycleRevision != _lifecycleRevision) return;

    final targetRequest = request;
    if (targetRequest == null) return;
    await populateFromRequest(targetRequest);
  }

  /// يملأ النموذج بالبيانات الكاملة للطلب المراد تعديله
  Future<void> populateFromRequest(RequestEntity request) async {
    if (!canEditOrder || !request.isPending) {
      CustomSnackbar.show(
        title: 'صلاحية غير متوفرة',
        message: 'لا تملك صلاحية تعديل طلب التوريد هذا.',
        type: SnackType.warning,
      );
      return;
    }
    final lifecycleRevision = _lifecycleRevision;

    isEditing.value = true;
    editingRequestId.value = request.requestId;
    selectedSaleType.value = request.saleType;
    notesController.text = request.requestNote ?? '';

    // تصفير السلة ووحدات التحكم السابقة
    clearProcurementCart();
    for (final controller in _packageQuantityControllers.values) {
      controller.clear();
    }

    await loadMyPos(
      preferredPosId: request.posId,
      preferredNetworkId: request.networkId,
    );
    if (lifecycleRevision != _lifecycleRevision) return;

    for (final item in request.items) {
      final pkg =
          availablePackages.firstWhereOrNull(
            (package) => package.packageId == item.packageId,
          ) ??
          item.voucherPackage ??
          PackageEntity(
            packageId: item.packageId,
            networkId: request.networkId,
            packageName:
                item.voucherPackage?.packageName ?? 'باقة #${item.packageId}',
            packageColor: item.voucherPackage?.packageColor,
            packageBalance: 0,
            packageVoucherCount:
                item.voucherPackage?.packageVoucherCount ?? 100,
            packageVoucherPrice: item.voucherPrice,
            packageDefaultCashDiscount: item.itemDiscount,
            packageDefaultCreditDiscount: item.itemDiscount,
            cashDiscountAmount: 0.0,
            creditDiscountAmount: 0.0,
            effectiveCashPrice: item.voucherPrice,
            effectiveCreditPrice: item.voucherPrice,
            status: true,
          );

      // التأكد من وجود الباقة في قائمة الباقات المعروضة حتى يظهر كرتها في الواجهة
      if (!availablePackages.any((p) => p.packageId == pkg.packageId)) {
        availablePackages.add(pkg);
      }

      // تعبئة حقل الكمية الخاص بالباقة مباشرة
      final qtyCtrl = quantityControllerForPackage(pkg.packageId);
      final countText = '${item.voucherCount}';
      qtyCtrl.value = TextEditingValue(
        text: countText,
        selection: TextSelection.collapsed(offset: countText.length),
      );

      final sheetSize = pkg.packageVoucherCount > 0
          ? pkg.packageVoucherCount
          : 100;
      procurementCart.add(
        ProcurementCartLineEntity(
          package: pkg,
          sheets: item.voucherCount / sheetSize,
          voucherCount: item.voucherCount,
        ),
      );
    }

    if (procurementCart.isNotEmpty) {
      final firstLine = procurementCart.first;
      _setSelectedPackage(firstLine.package);
      setVoucherCount(firstLine.voucherCount);
    }

    _refreshProcurementPresentation();
  }

  /// إرسال تحديثات الطلب المعلق إلى الخادم
  Future<void> updateOrder() async {
    if (!canEditOrder || isSubmitting.value || isClosed) return;

    final requestId = editingRequestId.value;
    final updateUseCase = updateRequestUseCase;
    if (!isEditing.value || requestId == null || updateUseCase == null) {
      CustomSnackbar.show(
        title: 'تعذر تعديل الطلب',
        message: 'بيانات الطلب المراد تعديله غير مكتملة.',
        type: SnackType.error,
      );
      return;
    }

    if (procurementCart.isEmpty) {
      CustomSnackbar.show(
        title: 'سلة التوريد فارغة',
        message: 'أضف باقة واحدة على الأقل إلى الطلب قبل إرسال التعديل.',
        type: SnackType.warning,
      );
      return;
    }

    var updated = false;
    try {
      isSubmitting.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جاري تحديث بيانات طلب التوريد...',
      );

      final payload = <String, dynamic>{
        'sale_type': selectedSaleType.value.wireValue,
        if (notesController.text.trim().isNotEmpty)
          'request_note': notesController.text.trim(),
        'items': procurementCart
            .map(
              (line) => {
                'package_id': line.package.packageId,
                'voucher_count': line.voucherCount,
              },
            )
            .toList(growable: false),
      };

      await updateUseCase(requestId, payload);
      if (isClosed) return;

      isEditing.value = false;
      editingRequestId.value = null;
      clearProcurementCart();
      clearVoucherQuantity();
      updated = true;
    } on AppException catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'فشل تعديل الطلب',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'فشل تعديل الطلب',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تعذر تعديل طلب التوريد.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (!isClosed) isSubmitting.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }

    if (!updated || isClosed) return;

    try {
      await CustomAnimationOverlay.showSuccess(
        message: 'تم حفظ تعديلات طلب التوريد بنجاح.',
      );
    } catch (_) {
      CustomSnackbar.show(
        title: 'تم حفظ التعديلات',
        message: 'تم تحديث الطلب، لكن تعذر عرض حركة النجاح.',
        type: SnackType.info,
      );
    }

    if (!isClosed) {
      try {
        Get.back<void>();
      } catch (_) {
        CustomSnackbar.show(
          title: 'تم تحديث الطلب',
          message: 'تم حفظ التعديلات، لكن تعذر إغلاق شاشة التعديل تلقائياً.',
          type: SnackType.info,
        );
      }
    }
  }

  Future<void> submitOrder() async {
    if (!canCreateOrder || isSubmitting.value || isClosed) return;
    if (formKey.currentState != null && !formKey.currentState!.validate()) {
      return;
    }

    var submitted = false;
    try {
      isSubmitting.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جاري تقديم طلب التوريد للشبكة...',
      );

      final posId = selectedPosId.value;
      if (posId == null) {
        CustomSnackbar.show(
          title: 'نقطة البيع مفقودة',
          message: 'يرجى اختيار نقطة البيع النشطة لتنفيذ الطلب باسمها.',
          type: SnackType.warning,
        );
        return;
      }

      final isAuthorizedPos = myPosList.any((pos) => pos.posId == posId);
      if (!isAuthorizedPos) {
        CustomSnackbar.show(
          title: 'نقطة البيع غير صالحة',
          message: 'نقطة البيع المحددة لم تعد متاحة أو سارية في حسابك.',
          type: SnackType.error,
        );
        return;
      }

      final networkId = selectedNetworkId.value;
      if (networkId == null) {
        CustomSnackbar.show(
          title: 'تحديد الشبكة مطلوب',
          message: 'يرجى اختيار شبكة الإنترنت الموردة للكروت.',
          type: SnackType.warning,
        );
        return;
      }

      final isLinkedNetwork = linkedNetworks.any(
        (link) => link.networkId == networkId,
      );
      if (!isLinkedNetwork) {
        CustomSnackbar.show(
          title: 'تعارض في الشبكة الموردة',
          message: 'الشبكة المحددة غير مرتبطة بنقطة البيع الحالية.',
          type: SnackType.error,
        );
        return;
      }

      if (procurementCart.isEmpty) {
        CustomSnackbar.show(
          title: 'سلة التوريد فارغة',
          message: 'أضف باقة واحدة على الأقل إلى الطلب قبل إرساله.',
          type: SnackType.warning,
        );
        return;
      }

      if (procurementCart.any((line) => line.package.networkId != networkId)) {
        CustomSnackbar.show(
          title: 'تعارض في الشبكة الموردة',
          message: 'تحتوي السلة على باقات لا تنتمي إلى الشبكة المحددة.',
          type: SnackType.error,
        );
        return;
      }

      if (!hasCurrentProcurementSnapshots) {
        final preRefreshTotal = checkoutNetAmount;
        final priceChanges = await refreshNetworkPackages();
        if (cartPricingRefreshError.value != null ||
            !hasCurrentProcurementSnapshots) {
          CustomSnackbar.show(
            title: 'تعذر تحديث التعرفة',
            message:
                cartPricingRefreshError.value ??
                'تعذر الحصول على تعرفة موقعة وحديثة من الخادم قبل الإرسال.',
            type: SnackType.error,
          );
          return;
        }

        if (priceChanges.isNotEmpty && Get.context != null) {
          if (CustomAnimationOverlay.isShowing) {
            await CustomAnimationOverlay.hide();
          }
          final accepted =
              await ProcurementActionDialogs.showPriceChangeNoticeDialog(
                context: Get.context!,
                priceChanges: priceChanges,
                oldTotal: preRefreshTotal,
                newTotal: checkoutNetAmount,
                currency: checkoutCurrency,
              );
          if (!accepted) return;

          await CustomAnimationOverlay.showLoading(
            message: 'جاري تقديم طلب التوريد بالتعرفة المعتمدة...',
          );
        }
      }

      final payload = <String, dynamic>{
        'network_id': networkId,
        'pos_id': posId,
        'sale_type': selectedSaleType.value.wireValue,
        if (notesController.text.trim().isNotEmpty)
          'request_note': notesController.text.trim(),
        'items': procurementCart
            .map(
              (line) => {
                'package_id': line.package.packageId,
                'voucher_count': line.voucherCount,
                'pricing_snapshot_token':
                    line.package.procurementPricingSnapshotToken,
              },
            )
            .toList(growable: false),
      };

      await createRequestUseCase(
        payload,
        idempotencyKey: _resolveCreateIdempotencyKey(payload),
      );
      if (isClosed) return;

      _clearPendingCreateIdempotencyKey();
      RequestStatusChangeNotifier.instance.notifyChanged();
      clearProcurementCart();
      clearVoucherQuantity();
      submitted = true;
    } on AppException catch (error) {
      if (!isClosed) {
        if (error.message.contains('تعرفة') ||
            error.message.contains('pricing') ||
            error.message.contains('سعر') ||
            error.message.contains('أسعار')) {
          packageErrorMessage.value = error.message;
        }
        CustomSnackbar.show(
          title: 'فشل تقديم الطلب',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'فشل تقديم الطلب',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تعذر إرسال طلب التوريد.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (!isClosed) isSubmitting.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }

    if (!submitted || isClosed) return;

    try {
      await CustomAnimationOverlay.showSuccess(
        message: 'تم تقديم طلب الكروت بنجاح وهو قيد الانتظار.',
      );
    } catch (_) {
      CustomSnackbar.show(
        title: 'تم تقديم الطلب',
        message: 'تم حفظ الطلب، لكن تعذر عرض حركة النجاح.',
        type: SnackType.info,
      );
    }

    if (!isClosed) {
      try {
        Get.back<void>();
      } catch (_) {
        CustomSnackbar.show(
          title: 'تم تقديم الطلب',
          message: 'تم إنشاء الطلب، لكن تعذر إغلاق الشاشة تلقائياً.',
          type: SnackType.info,
        );
      }
    }
  }

  Future<void> submitOrderAndClose() async {
    isEditing.value ? await updateOrder() : await submitOrder();
  }
}
