import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/enums/sale_type.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/workspace_service.dart';
import 'package:netsales/core/utils/idempotency_helper.dart';
import 'package:netsales/core/utils/voucher_sheet_calculator.dart';
import 'package:netsales/features/catalog/domain/entities/effective_package_discount_entity.dart';
import 'package:netsales/features/catalog/domain/entities/package_entity.dart';
import 'package:netsales/features/catalog/domain/usecases/get_effective_package_discounts_for_pos_use_case.dart';
import 'package:netsales/features/catalog/domain/usecases/get_packages_use_case.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/features/commercial/domain/usecases/get_network_pos_list_use_case.dart';
import 'package:netsales/features/invoices/domain/entities/direct_invoice_cart_line_entity.dart';
import 'package:netsales/features/invoices/domain/entities/direct_sale_invoice_item_input_entity.dart';
import 'package:netsales/features/invoices/domain/entities/invoice_entity.dart';
import 'package:netsales/features/invoices/domain/usecases/create_direct_sale_invoice_use_case.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// متحكم شاشة إصدار فاتورة مبيعات مباشرة لنقطة بيع (NetworkDirectInvoiceController)
///
/// مطابق بنسبة 100% في الهيكلية والمنطق وأسلوب الكود لدورة حياة [PosNewProcurementOrderController]:
/// - إدارة سلة كائنات نموذجية موحدة [DirectInvoiceCartLineEntity] مع دعم الحسابات الورقية.
/// - تثبيت رمز العملة المعروض في واجهة Checkout على (ر.ي).
/// - بحث خادمي متقدم مع Debounce وحماية من الاستجابات المتأخرة عبر تتبع المراجعات (_revision).
/// - دعم الترقيم والتحميل الإضافي للباقات عبر المؤشرات (Cursor Pagination) ومنع التكرار (knownIds).
/// - متحكمات كمية منفصلة للباقات ودوال معيارية [setPackageVoucherCount], [adjustPackageQuantity], [removeCartLine].
/// - قياسات مالية تقديرية دقيقة للخصم النقدي/الآجل، والمقبوض كاش، والمتبقي الآجل.
/// - توليد مفتاح منع التكرار [IdempotencyHelper] المرتبط ببصمة البيانات والمنفذ التجاري.
class NetworkDirectInvoiceController extends GetxController {
  final CreateDirectSaleInvoiceUseCase createDirectSaleInvoiceUseCase;
  final GetPackagesUseCase? getPackagesUseCase;
  final GetNetworkPosListUseCase? getNetworkPosListUseCase;
  final GetEffectivePackageDiscountsForPosUseCase?
  getEffectivePackageDiscountsForPosUseCase;

  NetworkDirectInvoiceController({
    required this.createDirectSaleInvoiceUseCase,
    this.getPackagesUseCase,
    this.getNetworkPosListUseCase,
    this.getEffectivePackageDiscountsForPosUseCase,
  });

  final formKey = GlobalKey<FormState>();

  // 1. سياق نقاط البيع المرتبطة بالشبكة
  final posLinks = <NetworkPosLinkEntity>[].obs;
  final posPickerLinks = <NetworkPosLinkEntity>[].obs;
  final selectedPosId = RxnInt();
  final isLoadingPosList = false.obs;
  final isLoadingMorePosList = false.obs;
  final hasMorePosLinks = false.obs;
  final posLinksCursor = RxnString();
  final posSearchQuery = ''.obs;
  int _posListRevision = 0;
  Worker? _posSearchWorker;
  Worker? _packageSearchWorker;
  final posErrorMessage = RxnString();
  final expandedInvoiceContext = ''.obs;

  void togglePosContextExpansion() {
    expandedInvoiceContext.value = expandedInvoiceContext.value == 'pos'
        ? ''
        : 'pos';
  }

  bool get isPosContextExpanded => expandedInvoiceContext.value == 'pos';

  NetworkPosLinkEntity? get activePosLink {
    final posId = selectedPosId.value;
    if (posId == null) return null;

    return posLinks.firstWhereOrNull(
      (link) => link.posId == posId && link.isActive,
    );
  }

  NetworkPosLinkEntity? get selectedPosLink => activePosLink;

  /// Only a currently active relationship may scope POS-specific package prices.
  /// A stale persisted/controller ID must never be sent to the catalog endpoint.
  int? get effectivePosId => activePosLink?.posId;

  void _clearPosDependentInvoiceState() {
    _clearEffectivePackageDiscounts();
    selectedPosId.value = null;
    expandedInvoiceContext.value = '';
    clearDirectInvoiceCart();
    _setSelectedPackage(null);
    availablePackages.clear();
    _hasCatalogPackages = false;
    packageNextCursor.value = null;
    packageErrorMessage.value = null;
    packageLoadMoreErrorMessage.value = null;
    _packageRevision++;
    isLoadingPackages.value = false;
    isLoadingMorePackages.value = false;
  }

  void _reconcilePosSelection() {
    final currentPosId = selectedPosId.value;
    final hasCurrentSelection = currentPosId != null &&
        posLinks.any((link) => link.posId == currentPosId && link.isActive);

    if (hasCurrentSelection) return;

    final nextPosId = posLinks.firstWhereOrNull((link) => link.isActive)?.posId;
    if (nextPosId == null) {
      _clearPosDependentInvoiceState();
      return;
    }

    _clearEffectivePackageDiscounts();
    selectedPosId.value = nextPosId;
    expandedInvoiceContext.value = '';
    clearDirectInvoiceCart();
    _setSelectedPackage(null);
    availablePackages.clear();
    packageNextCursor.value = null;
    _packageRevision++;
  }

  // 2. باقات الشبكة والبحث والترقيم الخادمي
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
  final effectiveDiscountsByPackageId =
      <int, EffectivePackageDiscountEntity>{}.obs;
  final isLoadingPackageDiscounts = false.obs;
  final packageDiscountError = RxnString();
  int _packageDiscountRevision = 0;
  int _lifecycleRevision = 0;
  int _packageRevision = 0;
  bool _suppressPackageSearchListener = false;
  bool _hasCatalogPackages = false;

  /// True once the unfiltered catalogue has confirmed at least one package.
  /// Search visibility must not depend on the current filtered result set.
  bool get hasCatalogPackages => _hasCatalogPackages;

  void _setSelectedPackage(PackageEntity? value) {
    selectedPackage.value = value;
    selectedPackageId.value = value?.packageId;
  }

  EffectivePackageDiscountEntity? discountForPackage(int packageId) =>
      effectiveDiscountsByPackageId[packageId];

  void _clearEffectivePackageDiscounts() {
    _packageDiscountRevision++;
    effectiveDiscountsByPackageId.clear();
    packageDiscountError.value = null;
    isLoadingPackageDiscounts.value = false;
  }

  void _applyEffectiveDiscountsToCart() {
    if (directInvoiceCart.isEmpty) return;
    final updatedLines = directInvoiceCart
        .map(
          (line) => DirectInvoiceCartLineEntity(
            package: line.package,
            voucherCount: line.voucherCount,
            sheets: line.sheets,
            effectiveDiscount: discountForPackage(line.packageId),
          ),
        )
        .toList(growable: false);
    directInvoiceCart.assignAll(updatedLines);
  }

  /// Loads current POS-effective discounts and discards stale POS responses.
  Future<void> loadEffectivePackageDiscounts() async {
    if (isClosed) return;
    final networkId = activeNetworkId;
    final posId = effectivePosId;
    final useCase = getEffectivePackageDiscountsForPosUseCase;

    if (networkId == null || posId == null) {
      _clearEffectivePackageDiscounts();
      return;
    }
    if (useCase == null) {
      _clearEffectivePackageDiscounts();
      packageDiscountError.value = 'لم تتم تهيئة خدمة تحميل خصومات نقطة البيع.';
      return;
    }

    final revision = ++_packageDiscountRevision;
    isLoadingPackageDiscounts.value = true;
    packageDiscountError.value = null;
    try {
      final discounts = await useCase(networkId: networkId, posId: posId);
      if (revision != _packageDiscountRevision ||
          isClosed ||
          networkId != activeNetworkId ||
          posId != effectivePosId) {
        return;
      }
      effectiveDiscountsByPackageId.assignAll({
        for (final discount in discounts)
          if (discount.packageId != null && discount.isEffectiveNow)
            discount.packageId!: discount,
      });
      _applyEffectiveDiscountsToCart();
    } catch (error) {
      if (revision != _packageDiscountRevision || isClosed) return;
      effectiveDiscountsByPackageId.clear();
      _applyEffectiveDiscountsToCart();
      packageDiscountError.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل التعرفات الخاصة بنقطة البيع.',
      );
    } finally {
      if (revision == _packageDiscountRevision && !isClosed) {
        isLoadingPackageDiscounts.value = false;
      }
    }
  }

  bool get isSelectedPackageInCart {
    final packageId = selectedPackage.value?.packageId;
    return packageId != null &&
        directInvoiceCart.any((line) => line.package.packageId == packageId);
  }

  // 4. سلة الفاتورة المباشرة ومتحكمات الكمية
  final directInvoiceCart = <DirectInvoiceCartLineEntity>[].obs;
  final Map<int, TextEditingController> _packageQuantityControllers = {};

  TextEditingController quantityControllerForPackage(int packageId) =>
      _packageQuantityControllers.putIfAbsent(
        packageId,
        TextEditingController.new,
      );

  bool get hasCartItems => directInvoiceCart.isNotEmpty;

  // للتوافق مع شاشات العرض القائمة
  List<DirectInvoiceCartLineEntity> get cart => directInvoiceCart;

  // 5. نوع البيع وشروط التسوية
  final selectedSaleType = SaleType.cash.obs;
  final paidAmountController = TextEditingController();
  final paidAmount = 0.0.obs;

  int get selectedSaleTypeIndex =>
      selectedSaleType.value == SaleType.cash ? 0 : 1;

  void setSaleTypeIndex(int index) {
    selectedSaleType.value = index == 0 ? SaleType.cash : SaleType.credit;
  }

  // 6. حالة الإرسال وبصمة مفتاح منع التكرار (Idempotency)
  final isSubmitting = false.obs;
  String? _pendingCreatePayloadSignature;
  String? _pendingCreateIdempotencyKey;

  String _resolveCreateIdempotencyKey(Map<String, dynamic> payload) {
    final signature = jsonEncode(payload);
    if (_pendingCreatePayloadSignature != signature ||
        _pendingCreateIdempotencyKey == null) {
      _pendingCreatePayloadSignature = signature;
      _pendingCreateIdempotencyKey = IdempotencyHelper.forSaleInvoice(
        selectedPosId.value,
      );
    }
    return _pendingCreateIdempotencyKey!;
  }

  void _clearPendingCreateIdempotencyKey() {
    _pendingCreatePayloadSignature = null;
    _pendingCreateIdempotencyKey = null;
  }

  int? get activeNetworkId {
    if (Get.isRegistered<WorkspaceService>()) {
      return WorkspaceService.to.savedActiveNetworkId;
    }
    return null;
  }

  /// عدد الباقات المختلفة المختارة في السلة
  int get cartPackagesCount => directInvoiceCart.length;

  /// إجمالي عدد الكروت في سلة الفاتورة
  int get checkoutTotalVouchers =>
      directInvoiceCart.fold<int>(0, (sum, line) => sum + line.voucherCount);

  /// رمز العملة الثابت المعروض في Checkout
  String get checkoutCurrency => 'ر.ي';

  /// إجمالي الفاتورة قبل الخصم وفق بيانات الباقات المحلية
  double get checkoutGrossAmount {
    return directInvoiceCart.fold<double>(
      0.0,
      (sum, line) => sum + line.lineGrossTotal,
    );
  }

  /// إجمالي الخصم المحلي بحسب نوع البيع المحدد
  double get checkoutDiscountAmount {
    final isCash = selectedSaleType.value == SaleType.cash;
    return directInvoiceCart.fold<double>(
      0.0,
      (sum, line) => sum + line.lineDiscountTotal(isCash),
    );
  }

  /// صافي الفاتورة التقديري المحسوب محلياً
  double get checkoutNetAmount {
    final net = checkoutGrossAmount - checkoutDiscountAmount;
    return net > 0 ? net : 0.0;
  }

  /// المبلغ المقبوض كاش في البيع الآجل
  double get checkoutPaidAmount {
    if (selectedSaleType.value != SaleType.credit) return 0.0;
    final paid = paidAmount.value;
    final net = checkoutNetAmount;
    return paid > net ? net : paid;
  }

  /// المتبقي الآجل المطلوب قيده كدين على نقطة البيع
  double get checkoutRemainingCreditAmount {
    if (selectedSaleType.value != SaleType.credit) return 0.0;
    final net = checkoutNetAmount;
    final paid = checkoutPaidAmount;
    final remaining = net - paid;
    return remaining > 0 ? remaining : 0.0;
  }

  bool get canSubmitInvoice {
    if (effectivePosId == null ||
        !hasCartItems ||
        isSubmitting.value ||
        isLoadingPackageDiscounts.value ||
        packageDiscountError.value != null ||
        getEffectivePackageDiscountsForPosUseCase == null) {
      return false;
    }
    if (selectedSaleType.value == SaleType.credit &&
        paidAmount.value > checkoutNetAmount) {
      return false;
    }
    return true;
  }

  /// الكمية الحالية لباقة معينة في السلة
  int cartQuantityForPackage(int packageId) {
    return directInvoiceCart
            .firstWhereOrNull((line) => line.package.packageId == packageId)
            ?.voucherCount ??
        0;
  }

  /// تعيين كمية كروت محددة لباقة في السلة مع ضبط وحدة التحكم النصية
  void setPackageVoucherCount(PackageEntity package, int voucherCount) {
    final netId = activeNetworkId;
    if (netId != null && package.networkId != netId) {
      CustomSnackbar.show(
        title: 'الباقة لا تتبع الشبكة المحددة',
        message: 'اختر باقة من كتالوج الشبكة الحالية.',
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

    final existingIndex = directInvoiceCart.indexWhere(
      (line) => line.package.packageId == package.packageId,
    );
    final currentCount = existingIndex == -1
        ? 0
        : directInvoiceCart[existingIndex].voucherCount;
    if (safeCount == currentCount) return;

    if (safeCount == 0) {
      if (existingIndex != -1) {
        directInvoiceCart.removeAt(existingIndex);
        _refreshInvoicePresentation();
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

    final line = DirectInvoiceCartLineEntity(
      package: package,
      voucherCount: safeCount,
      sheets: VoucherSheetCalculator.breakdown(
        safeCount,
        package.packageVoucherCount,
      ).totalSheetsFraction,
      effectiveDiscount: discountForPackage(package.packageId),
    );

    if (existingIndex == -1) {
      directInvoiceCart.add(line);
    } else {
      directInvoiceCart[existingIndex] = line;
    }
    _refreshInvoicePresentation();
  }

  /// تعديل سريع لكمية باقة بزيادة أو إنقاص محدد
  void adjustPackageQuantity(PackageEntity package, int delta) {
    if (delta == 0) return;
    setPackageVoucherCount(
      package,
      cartQuantityForPackage(package.packageId) + delta,
    );
  }

  /// للتوافق العكسي مع واجهات الاستدعاء السابقة
  void incrementQuantity(PackageEntity package) =>
      adjustPackageQuantity(package, 1);
  void decrementQuantity(PackageEntity package) =>
      adjustPackageQuantity(package, -1);

  /// حذف بند محدد من السلة
  void removeCartLine(int packageId) {
    final previousLength = directInvoiceCart.length;
    directInvoiceCart.removeWhere(
      (line) => line.package.packageId == packageId,
    );
    if (directInvoiceCart.length == previousLength) return;
    _refreshInvoicePresentation();
  }

  /// تفريغ السلة بالكامل
  void clearDirectInvoiceCart() {
    directInvoiceCart.clear();
    for (final controller in _packageQuantityControllers.values) {
      controller.clear();
    }
    _clearPendingCreateIdempotencyKey();
    _refreshInvoicePresentation();
  }

  void clearCart() => clearDirectInvoiceCart();

  void _refreshInvoicePresentation() {
    directInvoiceCart.refresh();
  }

  /// اختيار نقطة البيع المستلمة وتحديث الباقات
  Future<void> onPosSelected(int posId) async {
    final selectedLink = posLinks.firstWhereOrNull(
      (link) => link.posId == posId && link.isActive,
    );
    if (selectedLink == null) return;

    if (selectedPosId.value == posId) {
      expandedInvoiceContext.value = '';
      return;
    }
    _posListRevision++;
    isLoadingPosList.value = false;
    isLoadingMorePosList.value = false;
    _clearEffectivePackageDiscounts();
    selectedPosId.value = posId;
    expandedInvoiceContext.value = '';
    clearDirectInvoiceCart();
    _setSelectedPackage(null);
    availablePackages.clear();
    _hasCatalogPackages = false;
    await loadPackages();
  }

  void selectPos(int posId) => onPosSelected(posId);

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

  void _refreshPackageSearchResults() {
    final netId = activeNetworkId;
    if (netId != null && effectivePosId != null &&
        (_hasCatalogPackages || availablePackages.isNotEmpty)) {
      _fetchPackages(reset: true);
    }
  }

  @override
  void onInit() {
    super.onInit();

    _posSearchWorker = debounce(
      posSearchQuery,
      (_) => loadPosList(preserveSelection: true),
      time: const Duration(milliseconds: 350),
    );

    packageSearchController.addListener(() {
      if (!_suppressPackageSearchListener) {
        packageSearchQuery.value = packageSearchController.text.trim();
      }
    });

    _packageSearchWorker = debounce(
      packageSearchQuery,
      (_) => _refreshPackageSearchResults(),
      time: const Duration(milliseconds: 350),
    );

    paidAmountController.addListener(() {
      final parsed = double.tryParse(paidAmountController.text.trim()) ?? 0.0;
      paidAmount.value = parsed >= 0 ? parsed : 0.0;
    });

    ever(selectedSaleType, (_) => _refreshInvoicePresentation());

    unawaited(loadInitialData());
  }

  @override
  void onClose() {
    _posSearchWorker?.dispose();
    _packageSearchWorker?.dispose();
    packageSearchController.dispose();
    paidAmountController.dispose();
    _packageDiscountRevision++;
    isLoadingPackageDiscounts.value = false;
    for (final controller in _packageQuantityControllers.values) {
      controller.dispose();
    }
    _lifecycleRevision++;
    _packageRevision++;
    isLoadingPackages.value = false;
    isLoadingMorePackages.value = false;
    isLoadingPosList.value = false;
    _posListRevision++;
    isLoadingMorePosList.value = false;
    super.onClose();
  }

  Future<void> loadInitialData() async {
    // A direct invoice must always target an active, linked receiving POS.
    // Do not load the network-default catalog when no valid POS exists.
    await loadPosList();
    if (isClosed || effectivePosId == null) return;
    await loadPackages();
  }

  /// جلب قائمة نقاط البيع المرتبطة بالشبكة
  Future<void> loadPosList({
    bool preserveSelection = false,
    bool loadMore = false,
  }) async {
    final netId = activeNetworkId;
    if (netId == null) {
      posLinks.clear();
      posPickerLinks.clear();
      hasMorePosLinks.value = false;
      posLinksCursor.value = null;
      _clearPosDependentInvoiceState();
      return;
    }
    final useCase = getNetworkPosListUseCase;
    if (useCase == null) {
      posErrorMessage.value = 'لم تتم تهيئة خدمة تحميل نقاط البيع المرتبطة.';
      posLinks.clear();
      posPickerLinks.clear();
      hasMorePosLinks.value = false;
      _clearPosDependentInvoiceState();
      return;
    }
    if (loadMore &&
        (!hasMorePosLinks.value ||
            isLoadingPosList.value ||
            isLoadingMorePosList.value)) {
      return;
    }

    final revision = ++_posListRevision;
    final selectedLink = posLinks.firstWhereOrNull(
      (link) => link.posId == selectedPosId.value && link.isActive,
    );
    if (loadMore) {
      isLoadingMorePosList.value = true;
    } else {
      isLoadingPosList.value = true;
      posErrorMessage.value = null;
      posLinksCursor.value = null;
      hasMorePosLinks.value = false;
      posPickerLinks.clear();
    }

    try {
      final paginated = await useCase(
        networkId: netId,
        status: true,
        search: posSearchQuery.value.trim().isEmpty
            ? null
            : posSearchQuery.value.trim(),
        cursor: loadMore ? posLinksCursor.value : null,
        perPage: 20,
      );
      if (revision != _posListRevision ||
          netId != activeNetworkId ||
          isClosed) {
        return;
      }

      if (!loadMore) {
        posPickerLinks.assignAll(
          paginated.items.where((link) => link.isActive),
        );
        posLinks.assignAll(paginated.items.where((link) => link.isActive));
        if (preserveSelection &&
            selectedLink != null &&
            !posLinks.any((link) => link.posId == selectedLink.posId)) {
          posLinks.insert(0, selectedLink);
        }
      } else {
        final knownIds = posLinks.map((link) => link.posId).toSet();
        final knownPickerIds = posPickerLinks.map((link) => link.posId).toSet();
        for (final link in paginated.items.where((item) => item.isActive)) {
          if (knownIds.add(link.posId)) posLinks.add(link);
          if (knownPickerIds.add(link.posId)) posPickerLinks.add(link);
        }
      }
      posLinksCursor.value = paginated.nextCursor;
      hasMorePosLinks.value = paginated.hasMore;
      _reconcilePosSelection();
    } catch (error) {
      if (revision != _posListRevision || isClosed) return;
      posErrorMessage.value = AppException.sanitizeMessage(error);
      if (!loadMore) posPickerLinks.clear();
      if (!loadMore && !preserveSelection) {
        posLinks.clear();
        posLinksCursor.value = null;
        hasMorePosLinks.value = false;
        _clearPosDependentInvoiceState();
      }
    } finally {
      if (revision == _posListRevision && !isClosed) {
        isLoadingPosList.value = false;
        isLoadingMorePosList.value = false;
      }
    }
  }

  void onPosSearchChanged(String value) {
    posSearchQuery.value = value.trim();
  }

  Future<void> loadMorePosLinks() async {
    await loadPosList(preserveSelection: true, loadMore: true);
  }

  /// جلب أول صفحة من كتالوج الباقات لنقطة البيع المختارة
  Future<void> loadPackages() async {
    final netId = activeNetworkId;
    if (netId == null) return;

    _reconcilePosSelection();
    if (effectivePosId == null) {
      _clearPosDependentInvoiceState();
      return;
    }

    _suppressPackageSearchListener = true;
    packageSearchController.clear();
    packageSearchQuery.value = '';
    _suppressPackageSearchListener = false;
    packageNextCursor.value = null;
    packageLoadMoreErrorMessage.value = null;
    await _fetchPackages(reset: true);
    await loadEffectivePackageDiscounts();
  }

  /// تحميل المزيد من باقات الكتالوج (Cursor Pagination)
  Future<void> loadMorePackages() async {
    final netId = activeNetworkId;
    if (netId == null) return;
    _reconcilePosSelection();
    if (effectivePosId == null) {
      _clearPosDependentInvoiceState();
      return;
    }
    await _fetchPackages(reset: false);
  }

  Future<void> _fetchPackages({required bool reset}) async {
    final netId = activeNetworkId;
    if (netId == null || getPackagesUseCase == null) return;

    // Direct invoices require a currently active linked POS. Unlike the
    // general network catalog, this flow must never request default pricing.
    final posId = effectivePosId;
    if (posId == null) {
      _clearPosDependentInvoiceState();
      return;
    }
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
      packageLoadMoreErrorMessage.value = null;
    }

    final cursor = reset ? null : packageNextCursor.value;

    try {
      final paginated = await getPackagesUseCase!(
        networkId: netId,
        posId: posId,
        status: true,
        search: packageSearchQuery.value.isEmpty
            ? null
            : packageSearchQuery.value,
        cursor: cursor,
        perPage: 20,
      );

      if (revision != _packageRevision ||
          isClosed ||
          posId != effectivePosId) {
        return;
      }

      if (reset) {
        availablePackages.assignAll(paginated.items);
        if (packageSearchQuery.value.isEmpty) {
          _hasCatalogPackages = paginated.items.isNotEmpty;
        }
        packageNextCursor.value = paginated.nextCursor;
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
      if (revision != _packageRevision || isClosed) return;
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
      if (revision == _packageRevision && !isClosed) {
        isLoadingPackages.value = false;
        isLoadingMorePackages.value = false;
      }
    }
  }

  /// إرسال وإصدار الفاتورة المباشرة بعد اكتمال البيانات
  Future<void> submitDirectInvoice() async {
    if (!canSubmitInvoice || isClosed) return;

    final netId = activeNetworkId;
    final posId = effectivePosId;

    if (netId == null || posId == null) {
      CustomSnackbar.show(
        title: 'بيانات غير مكتملة',
        message: 'يرجى تحديد الشبكة ونقطة البيع المستلمة.',
        type: SnackType.error,
      );
      return;
    }

    final itemsPayload = directInvoiceCart
        .where((line) => line.voucherCount > 0)
        .map(
          (line) => DirectSaleInvoiceItemInputEntity(
            packageId: line.packageId,
            voucherCount: line.voucherCount,
          ),
        )
        .toList(growable: false);

    if (itemsPayload.isEmpty) {
      CustomSnackbar.show(
        title: 'السلة فارغة',
        message: 'يرجى اختيار باقة واحدة على الأقل وتحديد كميتها.',
        type: SnackType.warning,
      );
      return;
    }

    InvoiceEntity? createdInvoice;
    try {
      isSubmitting.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جاري إصدار فاتورة المبيعات المباشرة...',
      );

      final saleType = selectedSaleType.value;
      final paidAmountValue =
          saleType == SaleType.credit && paidAmount.value > 0
          ? paidAmount.value
          : null;
      final payloadMap = <String, dynamic>{
        'network_id': netId,
        'pos_id': posId,
        'sale_type': saleType.wireValue,
        'paid_amount': paidAmountValue,
        'items': itemsPayload
            .map(
              (item) => {
                'package_id': item.packageId,
                'voucher_count': item.voucherCount,
              },
            )
            .toList(growable: false),
      };

      final idempotencyKey = _resolveCreateIdempotencyKey(payloadMap);
      createdInvoice = await createDirectSaleInvoiceUseCase(
        networkId: netId,
        posId: posId,
        saleType: saleType,
        items: itemsPayload,
        idempotencyKey: idempotencyKey,
        paidAmount: paidAmountValue,
      );

      _clearPendingCreateIdempotencyKey();
    } on AppException catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر إنشاء الفاتورة',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (!isClosed) {
        CustomSnackbar.show(
          title: 'تعذر إنشاء الفاتورة',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تعذر إصدار فاتورة المبيعات المباشرة.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
      if (!isClosed) isSubmitting.value = false;
    }

    if (createdInvoice == null || isClosed) return;

    try {
      await CustomAnimationOverlay.showSuccess(
        message: 'تم تسجيل الفاتورة رقم ${createdInvoice.displayReference}',
      );
    } catch (_) {
      CustomSnackbar.show(
        title: 'تم إصدار الفاتورة بنجاح',
        message: 'تم الحفظ، لكن تعذر عرض حركة النجاح.',
        type: SnackType.info,
      );
    }

    if (isClosed) return;
    try {
      Get.back<void>();
      await Get.toNamed<void>(
        AppRoutes.saleInvoiceDetails,
        arguments: {
          'invoice_id': createdInvoice.invoiceId,
          'invoice': createdInvoice,
        },
      );
    } catch (_) {
      CustomSnackbar.show(
        title: 'الفاتورة محفوظة',
        message:
            'تعذر فتح تفاصيل الفاتورة تلقائياً. يمكنك فتحها من سجل الفواتير.',
        type: SnackType.info,
      );
    }
  }
}
