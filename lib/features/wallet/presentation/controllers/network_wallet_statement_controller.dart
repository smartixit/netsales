import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/enums/wallet_operation_type.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/features/wallet/domain/entities/network_wallet_entity.dart';
import 'package:netsales/features/wallet/domain/entities/network_wallet_log_entity.dart';
import 'package:netsales/features/wallet/domain/entities/wallet_log_entry.dart';
import 'package:netsales/features/wallet/domain/usecases/get_network_wallet_logs_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/get_network_wallet_use_case.dart';
import 'package:netsales/features/wallet/presentation/controllers/wallet_filter_controller.dart';
import 'package:netsales/features/workspace/presentation/controllers/network_workspace_controller.dart';

/// متحكم كشف حساب ودفتر أستاذ محفظة مزود الشبكة (Network Wallet Statement Controller)
///
/// متحكم تنفيذي للقراءة والتدقيق فقط خالٍ من أي دوال للتعديل أو الحذف اليدوي.
class NetworkWalletStatementController extends GetxController
    implements WalletFilterController {
  NetworkWalletStatementController({
    required this.getNetworkWalletUseCase,
    required this.getNetworkWalletLogsUseCase,
    this.initialNetworkId,
  });

  final GetNetworkWalletUseCase getNetworkWalletUseCase;
  final GetNetworkWalletLogsUseCase getNetworkWalletLogsUseCase;
  final int? initialNetworkId;

  // الحالات التفاعلية
  final Rxn<NetworkWalletEntity> wallet = Rxn<NetworkWalletEntity>();
  final RxList<NetworkWalletLogEntity> logs = <NetworkWalletLogEntity>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxnString errorMessage = RxnString();

  // الفلاتر
  @override
  final Rxn<WalletOperationType> selectedOperationType =
      Rxn<WalletOperationType>();
  @override
  final RxString searchQuery = ''.obs;
  final RxnString fromDate = RxnString();
  final RxnString toDate = RxnString();
  @override
  final TextEditingController searchController = TextEditingController();

  // الترقيم التدريجي بالمؤشر
  final RxnString nextCursor = RxnString();
  final RxBool hasMore = false.obs;
  final RxBool isTableView = false.obs;

  void setTableView(bool value) => isTableView.value = value;

  double get totalDeposits => logs
      .where((log) => log.isDeposit)
      .fold<double>(0, (sum, log) => sum + log.amount);

  double get totalWithdrawals => logs
      .where((log) => log.isWithdraw)
      .fold<double>(0, (sum, log) => sum + log.amount);

  Map<String, List<WalletLogEntry>> get groupedLogs {
    final grouped = <String, List<WalletLogEntry>>{};
    for (final log in logs) {
      final raw = log.logDate ?? log.createdAt ?? '';
      final parsed = DateTime.tryParse(raw);
      final key = parsed != null ? DateFormatter.date(parsed) : 'حركات أخرى';
      grouped.putIfAbsent(key, () => <WalletLogEntry>[]).add(log);
    }
    return grouped;
  }

  Timer? _searchDebounceTimer;
  int _requestRevision = 0;
  int? _resolvedNetworkId;

  @override
  void onInit() {
    super.onInit();
    _resolveContextAndLoad();
  }

  @override
  void onClose() {
    _requestRevision++;
    _searchDebounceTimer?.cancel();
    searchController.dispose();
    super.onClose();
  }

  void _resolveContextAndLoad() {
    // 1. استخراج معرف الشبكة من arguments
    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      _resolvedNetworkId = args['network_id'] as int?;
    }

    _resolvedNetworkId ??= initialNetworkId;

    // 2. إذا لم يتوفر، استخراجه من متحكم مساحة عمل الشبكة النشط
    if (_resolvedNetworkId == null &&
        Get.isRegistered<NetworkWorkspaceController>()) {
      final networkController = Get.find<NetworkWorkspaceController>();
      _resolvedNetworkId ??= networkController.selectedNetworkId.value;
    }

    loadWalletAndLogs();
  }

  /// تحميل بيانات محفظة الشبكة والسجلات الأولية
  Future<void> loadWalletAndLogs({bool isRefresh = false}) async {
    final revision = ++_requestRevision;
    if (!isRefresh) isLoading.value = true;
    isLoadingMore.value = false;
    nextCursor.value = null;
    hasMore.value = false;
    errorMessage.value = null;

    final netId = _resolvedNetworkId ?? 0;
    

    if (netId <= 0) {
      isLoading.value = false;
      errorMessage.value = 'يرجى اختيار الشبكة المزودة لاستعراض دفتر الأستاذ.';
      return;
    }

    try {
      final walletData = await getNetworkWalletUseCase(netId);
      if (isClosed || revision != _requestRevision) return;
      wallet.value = walletData;
      await _fetchLogsPage(isInitial: true, revision: revision);
    } catch (e) {
      if (isClosed || revision != _requestRevision) return;
      log(e.toString());
      errorMessage.value = AppException.sanitizeMessage(e);
    } finally {
      if (!isClosed && revision == _requestRevision) {
        isLoading.value = false;
      }
    }
  }

  /// تحميل المزيد من السجلات عبر المؤشر (Cursor Pagination)
  Future<void> loadMoreLogs() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value || wallet.value == null) {
      return;
    }

    final revision = _requestRevision;
    isLoadingMore.value = true;
    try {
      await _fetchLogsPage(isInitial: false, revision: revision);
    } catch (_) {
      // Keep previously loaded ledger rows intact after a transient page failure.
    } finally {
      if (!isClosed && revision == _requestRevision) {
        isLoadingMore.value = false;
      }
    }
  }

  Future<void> _fetchLogsPage({
    required bool isInitial,
    required int revision,
  }) async {
    final currentWallet = wallet.value;
    if (currentWallet == null) return;

    final walletId = currentWallet.walletId;
    final operationType = selectedOperationType.value;
    final from = fromDate.value;
    final to = toDate.value;
    final search = searchQuery.value.trim();
    final cursor = isInitial ? null : nextCursor.value;
    final PaginatedList<NetworkWalletLogEntity> pageResult =
        await getNetworkWalletLogsUseCase(
          walletId: walletId,
          operationType: operationType,
          fromDate: from,
          toDate: to,
          search: search.isEmpty ? null : search,
          cursor: cursor,
          perPage: 15,
        );

    if (isClosed ||
        revision != _requestRevision ||
        wallet.value?.walletId != walletId ||
        operationType != selectedOperationType.value ||
        from != fromDate.value ||
        to != toDate.value ||
        search != searchQuery.value.trim() ||
        cursor != (isInitial ? null : nextCursor.value)) {
      return;
    }

    if (isInitial) {
      logs.assignAll(pageResult.items);
    } else {
      final knownIds = logs.map((entry) => entry.logId).toSet();
      logs.addAll(
        pageResult.items.where((entry) => knownIds.add(entry.logId)),
      );
    }

    nextCursor.value = pageResult.nextCursor;
    hasMore.value = pageResult.hasMore;
  }

  /// تغيير فلتر نوع الحركة (الكل / إيداع / سحب)
  @override
  void setOperationFilter(WalletOperationType? type) {
    if (selectedOperationType.value == type) return;
    selectedOperationType.value = type;
    nextCursor.value = null;
    loadWalletAndLogs(isRefresh: true);
  }

  /// تعيين فلاتر التاريخ
  void setDateFilter(String? from, String? to) {
    fromDate.value = from;
    toDate.value = to;
    nextCursor.value = null;
    loadWalletAndLogs(isRefresh: true);
  }

  /// مسح فلاتر التاريخ
  void clearDateFilter() {
    fromDate.value = null;
    toDate.value = null;
    nextCursor.value = null;
    loadWalletAndLogs(isRefresh: true);
  }

  @override
  void clearSearch() {
    _searchDebounceTimer?.cancel();
    if (searchController.text.isEmpty && searchQuery.value.isEmpty) return;
    searchController.clear();
    searchQuery.value = '';
    loadWalletAndLogs(isRefresh: true);
  }

  @override
  void clearFilters() {
    _searchDebounceTimer?.cancel();
    final changed = searchController.text.isNotEmpty ||
        searchQuery.value.isNotEmpty ||
        selectedOperationType.value != null;
    searchController.clear();
    searchQuery.value = '';
    selectedOperationType.value = null;
    if (changed) loadWalletAndLogs(isRefresh: true);
  }

  /// البحث المؤجل (Debounced Search)
  @override
  void onSearchChanged(String query) {
    final nextQuery = query.trim();
    if (searchQuery.value == nextQuery) return;

    searchQuery.value = nextQuery;
    nextCursor.value = null;
    hasMore.value = false;
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (searchQuery.value == nextQuery) {
        loadWalletAndLogs(isRefresh: true);
      }
    });
  }
}
