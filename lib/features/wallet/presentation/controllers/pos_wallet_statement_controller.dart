import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/enums/wallet_operation_type.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_entity.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_log_entity.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_operation_result_entity.dart';
import 'package:netsales/features/wallet/domain/entities/wallet_log_entry.dart';
import 'package:netsales/features/wallet/domain/usecases/deposit_pos_wallet_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/get_pos_wallet_by_network_and_pos_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/get_pos_wallet_logs_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/transfer_network_to_pos_wallet_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/update_pos_credit_limit_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/withdraw_pos_wallet_use_case.dart';
import 'package:netsales/features/wallet/presentation/controllers/wallet_filter_controller.dart';
import 'package:netsales/features/workspace/presentation/controllers/pos_workspace_controller.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

enum PosWalletRecordAction { deposit, withdraw, transferFromNetwork }

/// متحكم كشف حساب ودفتر أستاذ محفظة نقطة البيع.
class PosWalletStatementController extends GetxController
    implements WalletFilterController {
  PosWalletStatementController({
    required this.getPosWalletByNetworkAndPosUseCase,
    required this.getPosWalletLogsUseCase,
    required this.depositPosWalletUseCase,
    required this.withdrawPosWalletUseCase,
    required this.transferNetworkToPosWalletUseCase,
    required this.updatePosCreditLimitUseCase,
    this.initialNetworkId,
    this.initialPosId,
  });

  final GetPosWalletByNetworkAndPosUseCase getPosWalletByNetworkAndPosUseCase;
  final GetPosWalletLogsUseCase getPosWalletLogsUseCase;
  final DepositPosWalletUseCase depositPosWalletUseCase;
  final WithdrawPosWalletUseCase withdrawPosWalletUseCase;
  final TransferNetworkToPosWalletUseCase transferNetworkToPosWalletUseCase;
  final UpdatePosCreditLimitUseCase updatePosCreditLimitUseCase;
  final int? initialNetworkId;
  final int? initialPosId;

  final Rxn<PosWalletEntity> wallet = Rxn<PosWalletEntity>();
  final RxList<PosWalletLogEntity> logs = <PosWalletLogEntity>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isRefreshingWallet = false.obs;
  final RxBool isLoadingLogs = true.obs;
  final RxBool isRefreshingLogs = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isPreservingLogs = false.obs;
  final RxBool isSubmittingRecord = false.obs;
  final Rxn<PosWalletRecordAction> selectedRecordAction =
      Rxn<PosWalletRecordAction>();
  final RxBool isBalanceHidden = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString logsError = RxnString();
  final RxnString loadMoreError = RxnString();

  @override
  final Rxn<WalletOperationType> selectedOperationType =
      Rxn<WalletOperationType>();
  @override
  final RxString searchQuery = ''.obs;
  @override
  final RxnString fromDate = RxnString();
  @override
  final RxnString toDate = RxnString();
  @override
  final TextEditingController searchController = TextEditingController();

  final TextEditingController recordAmountController = TextEditingController();
  final TextEditingController recordStatementController =
      TextEditingController();
  final GlobalKey<FormState> recordFormKey = GlobalKey<FormState>();
  final TextEditingController creditLimitController = TextEditingController();
  final GlobalKey<FormState> creditLimitFormKey = GlobalKey<FormState>();
  final RxBool isUpdatingCreditLimit = false.obs;

  final RxnString nextCursor = RxnString();
  final RxBool hasMore = false.obs;
  final RxBool isTableView = false.obs;

  Timer? _searchDebounceTimer;
  int _walletRevision = 0;
  int _logsRevision = 0;
  int? _resolvedNetworkId;
  int? _resolvedPosId;

  void setTableView(bool value) => isTableView.value = value;
  void toggleBalanceVisibility() => isBalanceHidden.toggle();

  Map<String, List<WalletLogEntry>> get groupedLogs {
    final grouped = <String, List<WalletLogEntry>>{};
    for (final log in logs) {
      final raw = log.logDate ?? log.createdAt ?? '';
      final parsed = DateTime.tryParse(raw);
      final key = parsed != null
          ? DateFormatter.dateTime(parsed)
          : 'حركات أخرى';
      grouped.putIfAbsent(key, () => <WalletLogEntry>[]).add(log);
    }
    return grouped;
  }

  bool get canManageCreditLimit =>
      PermissionService.to.can(AppPermissions.posWalletsManageCreditLimit);

  /// الإجراءات التي تسمح بها صلاحيات مساحة العمل الحالية.
  List<PosWalletRecordAction> get availableRecordActions => [
    if (PermissionService.to.can(AppPermissions.posWalletsDeposit))
      PosWalletRecordAction.deposit,
    if (PermissionService.to.can(AppPermissions.posWalletsWithdraw))
      PosWalletRecordAction.withdraw,
    if (PermissionService.to.can(AppPermissions.posWalletsTransferFromNetwork))
      PosWalletRecordAction.transferFromNetwork,
  ];

  /// تهيئة حالة نموذج الحركة عند فتح الورقة الموحدة.
  void prepareRecordSheet() {
    if (isSubmittingRecord.value) return;
    recordAmountController.clear();
    recordStatementController.clear();
    final actions = availableRecordActions;
    selectedRecordAction.value = actions.isEmpty ? null : actions.first;
  }

  /// تغيير نوع الحركة دون إعادة إنشاء النموذج أو فقدان مدخلاته.
  void selectRecordAction(PosWalletRecordAction action) {
    if (isSubmittingRecord.value || !availableRecordActions.contains(action)) {
      return;
    }
    selectedRecordAction.value = action;
  }

  bool get hasActiveFilters =>
      searchQuery.value.trim().isNotEmpty ||
      selectedOperationType.value != null ||
      fromDate.value != null ||
      toDate.value != null;

  @override
  void onInit() {
    super.onInit();
    _resolveContextAndLoad();
  }

  @override
  void onClose() {
    ++_walletRevision;
    ++_logsRevision;
    _searchDebounceTimer?.cancel();
    searchController.dispose();
    recordAmountController.dispose();
    recordStatementController.dispose();
    creditLimitController.dispose();
    super.onClose();
  }

  void _resolveContextAndLoad() {
    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      _resolvedNetworkId = args['network_id'] as int?;
      _resolvedPosId = args['pos_id'] as int?;
    }

    _resolvedNetworkId ??= initialNetworkId;
    _resolvedPosId ??= initialPosId;

    if ((_resolvedPosId == null || _resolvedNetworkId == null) &&
        Get.isRegistered<PosWorkspaceController>()) {
      final posController = Get.find<PosWorkspaceController>();
      _resolvedPosId ??= posController.activePos.value?.posId;
      _resolvedNetworkId ??= posController.selectedNetworkLink.value?.networkId;
    }

    loadWalletAndLogs();
  }

  /// تحديث بيانات المحفظة ثم طلب السجلات بشكل مستقل عن حالة تحميل البطاقة.
  Future<void> loadWalletAndLogs({bool isRefresh = false}) async {
    final revision = ++_walletRevision;
    if (isRefresh && wallet.value != null) {
      isRefreshingWallet.value = true;
    } else {
      isLoading.value = true;
    }
    errorMessage.value = null;

    final networkId = _resolvedNetworkId ?? 0;
    final posId = _resolvedPosId ?? 0;
    if (networkId <= 0 || posId <= 0) {
      errorMessage.value =
          'يرجى اختيار نقطة البيع والشبكة المزودة لاستعراض المحفظة.';
      isLoading.value = false;
      isRefreshingWallet.value = false;
      return;
    }

    try {
      // Start the ledger refresh immediately; it must not wait for the wallet
      // summary request before the statement section can show its own shimmer.
      final existingWallet = wallet.value;
      final Future<void>? pendingLogs = existingWallet == null
          ? null
          : loadLogs(refresh: true, preserveExisting: isRefresh);
      final result = await getPosWalletByNetworkAndPosUseCase(
        networkId: networkId,
        posId: posId,
      );
      if (isClosed || revision != _walletRevision) return;
      wallet.value = result;

      // The wallet summary and ledger have independent loading lifecycles.
      // Release the summary state as soon as its data is available so the
      // screen can render the card while the first ledger page is loading.
      isLoading.value = false;
      isRefreshingWallet.value = false;

      if (pendingLogs != null) {
        await pendingLogs;
      } else {
        await loadLogs(refresh: true);
      }
    } catch (error) {
      if (isClosed || revision != _walletRevision) return;
      errorMessage.value = AppException.sanitizeMessage(error);
    } finally {
      if (!isClosed && revision == _walletRevision) {
        isLoading.value = false;
        isRefreshingWallet.value = false;
      }
    }
  }

  /// جلب صفحة دفتر الأستاذ من الخادم باستخدام المرشحات الحالية ومؤشر الصفحة.
  Future<void> loadLogs({
    bool refresh = true,
    bool preserveExisting = false,
  }) async {
    if (refresh) {
      _searchDebounceTimer?.cancel();
      _searchDebounceTimer = null;
    }
    final currentWallet = wallet.value;
    if (currentWallet == null) return;
    if (!refresh &&
        (isLoadingLogs.value ||
            isLoadingMore.value ||
            isPreservingLogs.value ||
            !hasMore.value)) {
      return;
    }

    final revision = ++_logsRevision;
    final walletId = currentWallet.walletId;
    final operationType = selectedOperationType.value;
    final from = fromDate.value;
    final to = toDate.value;
    final search = searchQuery.value.trim();
    final cursor = refresh ? null : nextCursor.value;
    final preserveCurrentPage =
        refresh && preserveExisting && logs.isNotEmpty && !isLoadingLogs.value;

    if (refresh) {
      isLoadingLogs.value = !preserveCurrentPage;
      isRefreshingLogs.value = preserveCurrentPage;
      isPreservingLogs.value = preserveCurrentPage;
      isLoadingMore.value = false;
      logsError.value = null;
      loadMoreError.value = null;
      if (!preserveCurrentPage) {
        nextCursor.value = null;
        hasMore.value = false;
      }
    } else {
      isLoadingMore.value = true;
      loadMoreError.value = null;
    }

    try {
      final PaginatedList<PosWalletLogEntity> page =
          await getPosWalletLogsUseCase(
            walletId: walletId,
            operationType: operationType,
            fromDate: from,
            toDate: to,
            search: search.isEmpty ? null : search,
            cursor: cursor,
            perPage: 15,
          );

      if (isClosed ||
          revision != _logsRevision ||
          wallet.value?.walletId != walletId ||
          operationType != selectedOperationType.value ||
          from != fromDate.value ||
          to != toDate.value ||
          search != searchQuery.value.trim() ||
          cursor != (refresh ? null : nextCursor.value)) {
        return;
      }

      if (refresh) {
        logs.assignAll(page.items);
      } else {
        final knownIds = logs.map((entry) => entry.logId).toSet();
        logs.addAll(page.items.where((entry) => knownIds.add(entry.logId)));
      }
      nextCursor.value = page.nextCursor;
      hasMore.value = page.hasMore;
      isPreservingLogs.value = false;
      logsError.value = null;
      loadMoreError.value = null;
    } catch (error) {
      if (isClosed || revision != _logsRevision) return;
      final message = AppException.sanitizeMessage(error);
      if (refresh) {
        logsError.value = message;
        isPreservingLogs.value = preserveCurrentPage && logs.isNotEmpty;
      } else {
        loadMoreError.value = message;
      }
    } finally {
      if (!isClosed && revision == _logsRevision) {
        isLoadingLogs.value = false;
        isRefreshingLogs.value = false;
        isLoadingMore.value = false;
        if (logsError.value == null) isPreservingLogs.value = false;
      }
    }
  }

  Future<void> loadMoreLogs() => loadLogs(refresh: false);

  @override
  void setOperationFilter(WalletOperationType? type) {
    if (selectedOperationType.value == type) return;
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = null;
    selectedOperationType.value = type;
    loadLogs(refresh: true);
  }

  @override
  void setDateFilter(String? from, String? to) {
    if (fromDate.value == from && toDate.value == to) return;
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = null;
    fromDate.value = from;
    toDate.value = to;
    loadLogs(refresh: true);
  }

  @override
  void clearSearch() {
    _searchDebounceTimer?.cancel();
    if (searchController.text.isEmpty && searchQuery.value.isEmpty) return;
    searchController.clear();
    searchQuery.value = '';
    loadLogs(refresh: true);
  }

  @override
  void clearFilters() {
    _searchDebounceTimer?.cancel();
    final changed = hasActiveFilters || searchController.text.isNotEmpty;
    searchController.clear();
    searchQuery.value = '';
    selectedOperationType.value = null;
    fromDate.value = null;
    toDate.value = null;
    if (changed) loadLogs(refresh: true);
  }

  @override
  void onSearchChanged(String query) {
    final nextQuery = query.trim();
    if (searchQuery.value == nextQuery) return;
    searchQuery.value = nextQuery;
    isRefreshingLogs.value = false;
    isPreservingLogs.value = false;
    logsError.value = null;
    ++_logsRevision;
    nextCursor.value = null;
    hasMore.value = false;
    isLoadingMore.value = false;
    loadMoreError.value = null;
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (!isClosed && searchQuery.value == nextQuery) {
        loadLogs(refresh: true);
      }
    });
  }

  void prepareCreditLimitEditor() {
    creditLimitController.text =
        wallet.value?.creditLimit?.toStringAsFixed(2) ?? '';
  }

  Future<bool> submitCreditLimit() async {
    if (creditLimitFormKey.currentState?.validate() != true) return false;
    final amount = double.tryParse(
      AmountFormatter.clean(creditLimitController.text),
    );
    if (amount == null || !amount.isFinite || amount < 0) return false;
    return updateCreditLimit(amount);
  }

  /// تحديث سقف التسهيل الائتماني وفق الصلاحية والقيود المحاسبية المعتمدة في الخادم.
  Future<bool> updateCreditLimit(double? creditLimit) async {
    if (!canManageCreditLimit) {
      CustomSnackbar.show(
        title: 'لا تملك الصلاحية',
        message: 'لا تملك صلاحية إدارة السقف الائتماني لهذه المحفظة.',
        type: SnackType.warning,
      );
      return false;
    }

    if (isUpdatingCreditLimit.value || wallet.value == null) return false;
    if (creditLimit != null && (!creditLimit.isFinite || creditLimit < 0)) {
      return false;
    }
    if (creditLimit != null &&
        creditLimitFormKey.currentState?.validate() != true) {
      return false;
    }

    var submitted = false;
    var successMessage = '';
    try {
      isUpdatingCreditLimit.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جارٍ تحديث السقف الائتماني...',
      );

      final result = await updatePosCreditLimitUseCase(
        walletId: wallet.value!.walletId,
        creditLimit: creditLimit,
      );
      submitted = true;
      successMessage = result.message;
      if (!isClosed) {
        wallet.value = result.wallet;
        creditLimitController.text =
            result.wallet.creditLimit?.toStringAsFixed(2) ?? '';
      }
    } on AppException catch (error) {
      if (!submitted && !isClosed) {
        CustomSnackbar.show(
          title: 'تعذر تحديث السقف الائتماني',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (!submitted && !isClosed) {
        CustomSnackbar.show(
          title: 'خطأ غير متوقع',
          message: AppException.sanitizeMessage(error),
          type: SnackType.error,
        );
      }
    } finally {
      if (!isClosed) isUpdatingCreditLimit.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }

    if (submitted && !isClosed) {
      await CustomAnimationOverlay.showSuccess(message: successMessage);
    }
    return submitted;
  }

  /// تنفيذ الإيداع أو السحب أو التغذية الذرية من خزينة الشبكة.
  Future<bool> submitRecord() async {
    final action = selectedRecordAction.value;
    if (action == null) return false;

    final requiredPermission = switch (action) {
      PosWalletRecordAction.deposit => AppPermissions.posWalletsDeposit,
      PosWalletRecordAction.withdraw => AppPermissions.posWalletsWithdraw,
      PosWalletRecordAction.transferFromNetwork =>
        AppPermissions.posWalletsTransferFromNetwork,
    };

    if (!PermissionService.to.can(requiredPermission)) {
      CustomSnackbar.show(
        title: 'لا تملك الصلاحية',
        message: 'لا تملك صلاحية تنفيذ هذه الحركة المالية.',
        type: SnackType.warning,
      );
      return false;
    }

    if (isSubmittingRecord.value ||
        wallet.value == null ||
        recordFormKey.currentState?.validate() != true) {
      return false;
    }

    final amount = double.tryParse(
      AmountFormatter.clean(recordAmountController.text),
    );
    if (amount == null || !amount.isFinite || amount <= 0) return false;

    final currentWallet = wallet.value!;
    final statement = recordStatementController.text.trim();
    var submitted = false;
    var successMessage = '';
    var refreshLedgerAfterMutation = false;

    try {
      isSubmittingRecord.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جارٍ تنفيذ الحركة المالية وتحديث دفتر الأستاذ...',
      );

      final PosWalletOperationResultEntity result = switch (action) {
        PosWalletRecordAction.deposit => await depositPosWalletUseCase(
          walletId: currentWallet.walletId,
          amount: amount,
          statement: statement,
        ),
        PosWalletRecordAction.withdraw => await withdrawPosWalletUseCase(
          walletId: currentWallet.walletId,
          amount: amount,
          statement: statement,
        ),
        PosWalletRecordAction.transferFromNetwork =>
          await transferNetworkToPosWalletUseCase(
            networkId: currentWallet.networkId,
            posId: currentWallet.posId,
            amount: amount,
            statement: statement,
          ),
      };

      submitted = true;
      successMessage = result.message;

      if (!isClosed) {
        wallet.value = result.wallet;
        recordAmountController.clear();
        recordStatementController.clear();

        final createdLog = result.log;
        if (createdLog != null &&
            createdLog.walletId == currentWallet.walletId &&
            createdLog.logId > 0 &&
            !hasActiveFilters) {
          final hadPendingLogLoad =
              isLoadingLogs.value ||
              isLoadingMore.value ||
              _searchDebounceTimer != null;
          _searchDebounceTimer?.cancel();
          _searchDebounceTimer = null;
          ++_logsRevision;
          isLoadingLogs.value = false;
          isLoadingMore.value = false;
          logs.removeWhere((entry) => entry.logId == createdLog.logId);
          logs.insert(0, createdLog);
          logsError.value = null;
          isPreservingLogs.value = false;
          refreshLedgerAfterMutation = hadPendingLogLoad;
        } else {
          // Re-read the server-filtered first page when local insertion would
          // violate the active filters, without hiding the current ledger.
          refreshLedgerAfterMutation = true;
        }

        // The full-screen mutation overlay must be removed before the ledger
        // shimmer starts; otherwise it would be rendered underneath the route.
        if (refreshLedgerAfterMutation && CustomAnimationOverlay.isShowing) {
          await CustomAnimationOverlay.hide();
        }
        if (refreshLedgerAfterMutation && !isClosed) {
          await loadLogs(refresh: true, preserveExisting: true);
        }
      }
    } on AppException catch (error) {
      if (!submitted && !isClosed) {
        CustomSnackbar.show(
          title: 'تعذر تنفيذ الحركة المالية',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (!submitted && !isClosed) {
        CustomSnackbar.show(
          title: 'خطأ غير متوقع',
          message: AppException.sanitizeMessage(error),
          type: SnackType.error,
        );
      }
    } finally {
      if (!isClosed) isSubmittingRecord.value = false;

      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }

    if (submitted && !isClosed) {
      await CustomAnimationOverlay.showSuccess(message: successMessage);
    }

    return submitted;
  }
}
