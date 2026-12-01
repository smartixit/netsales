import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/enums/wallet_operation_type.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_entity.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_log_entity.dart';
import 'package:netsales/features/wallet/domain/entities/wallet_log_entry.dart';
import 'package:netsales/features/wallet/domain/usecases/get_pos_wallet_by_network_and_pos_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/get_pos_wallet_logs_use_case.dart';
import 'package:netsales/features/wallet/presentation/controllers/wallet_filter_controller.dart';
import 'package:netsales/features/workspace/presentation/controllers/pos_workspace_controller.dart';

/// متحكم كشف حساب ودفتر أستاذ محفظة نقطة البيع (POS Wallet Statement Controller)
class PosWalletStatementController extends GetxController
    implements WalletFilterController {
  PosWalletStatementController({
    required this.getPosWalletByNetworkAndPosUseCase,
    required this.getPosWalletLogsUseCase,
    this.initialNetworkId,
    this.initialPosId,
  });

  final GetPosWalletByNetworkAndPosUseCase getPosWalletByNetworkAndPosUseCase;
  final GetPosWalletLogsUseCase getPosWalletLogsUseCase;
  final int? initialNetworkId;
  final int? initialPosId;

  // الحالات التفاعلية
  final Rxn<PosWalletEntity> wallet = Rxn<PosWalletEntity>();
  final RxList<PosWalletLogEntity> logs = <PosWalletLogEntity>[].obs;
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
  int? _resolvedPosId;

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
    // 1. محاولة أخذ المعرفات من الـ arguments
    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      _resolvedNetworkId = args['network_id'] as int?;
      _resolvedPosId = args['pos_id'] as int?;
    }

    _resolvedNetworkId ??= initialNetworkId;
    _resolvedPosId ??= initialPosId;

    // 2. إذا لم تتوافر، نأخذها من متحكم مساحة العمل الحالية
    if ((_resolvedPosId == null || _resolvedNetworkId == null) &&
        Get.isRegistered<PosWorkspaceController>()) {
      final posController = Get.find<PosWorkspaceController>();
      _resolvedPosId ??= posController.activePos.value?.posId;
      _resolvedNetworkId ??= posController.selectedNetworkLink.value?.networkId;
    }

    loadWalletAndLogs();
  }

  /// تحميل بيانات المحفظة والسجلات الأولية
  Future<void> loadWalletAndLogs({bool isRefresh = false}) async {
    final revision = ++_requestRevision;
    if (!isRefresh) isLoading.value = true;
    isLoadingMore.value = false;
    nextCursor.value = null;
    hasMore.value = false;
    errorMessage.value = null;

    final netId = _resolvedNetworkId ?? 0;
    final pId = _resolvedPosId ?? 0;

    if (netId <= 0 || pId <= 0) {
      isLoading.value = false;
      errorMessage.value = 'يرجى اختيار نقطة البيع والشبكة المزودة لاستعراض المحفظة.';
      return;
    }

    try {
      final walletData = await getPosWalletByNetworkAndPosUseCase(
        networkId: netId,
        posId: pId,
      );
      if (isClosed || revision != _requestRevision) return;
      wallet.value = walletData;
      await _fetchLogsPage(isInitial: true, revision: revision);
    } catch (e) {
      if (isClosed || revision != _requestRevision) return;
      
      errorMessage.value = AppException.sanitizeMessage(e);
    } finally {
      if (!isClosed && revision == _requestRevision) {
        isLoading.value = false;
      }
    }
  }

  /// تحميل المزيد من السجلات (Cursor Pagination)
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
    final PaginatedList<PosWalletLogEntity> pageResult =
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
