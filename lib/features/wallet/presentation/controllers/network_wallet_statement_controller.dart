import 'dart:async';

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

/// متحكم كشف حساب ودفتر أستاذ خزينة الشبكة.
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

  final Rxn<NetworkWalletEntity> wallet = Rxn<NetworkWalletEntity>();
  final RxList<NetworkWalletLogEntity> logs = <NetworkWalletLogEntity>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isRefreshingWallet = false.obs;
  final RxBool isLoadingLogs = true.obs;
  final RxBool isRefreshingLogs = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isPreservingLogs = false.obs;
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

  final RxnString nextCursor = RxnString();
  final RxBool hasMore = false.obs;
  final RxBool isTableView = false.obs;

  Timer? _searchDebounceTimer;
  int _walletRevision = 0;
  int _logsRevision = 0;
  int? _resolvedNetworkId;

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
    super.onClose();
  }

  void _resolveContextAndLoad() {
    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      _resolvedNetworkId = args['network_id'] as int?;
    }
    _resolvedNetworkId ??= initialNetworkId;

    if (_resolvedNetworkId == null &&
        Get.isRegistered<NetworkWorkspaceController>()) {
      final networkController = Get.find<NetworkWorkspaceController>();
      _resolvedNetworkId ??= networkController.selectedNetworkId.value;
    }

    loadWalletAndLogs();
  }

  Future<void> loadWalletAndLogs({bool isRefresh = false}) async {
    final revision = ++_walletRevision;
    if (isRefresh && wallet.value != null) {
      isRefreshingWallet.value = true;
    } else {
      isLoading.value = true;
    }
    errorMessage.value = null;

    final networkId = _resolvedNetworkId ?? 0;
    if (networkId <= 0) {
      errorMessage.value = 'يرجى اختيار الشبكة المزودة لاستعراض دفتر الأستاذ.';
      isLoading.value = false;
      isRefreshingWallet.value = false;
      return;
    }

    try {
      // Request statement refresh concurrently with wallet summary retrieval.
      final existingWallet = wallet.value;
      final Future<void>? pendingLogs = existingWallet == null
          ? null
          : loadLogs(refresh: true, preserveExisting: isRefresh);
      final result = await getNetworkWalletUseCase(networkId);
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
      final PaginatedList<NetworkWalletLogEntity> page =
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
}
