import 'dart:async';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:netsales/core/constants/storage_keys.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/enums/app_workspace.dart';
import 'package:netsales/core/enums/role_key.dart';
import 'package:netsales/core/enums/role_scope.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/presentation/enums/enum_presentation.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/session_service.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/services/storage_service.dart';
import 'package:netsales/core/services/workspace_service.dart';
import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/core/utils/greeting_formatter.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_preview_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/domain/usecases/confirm_network_pos_link_challenge_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_pos_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_pos_networks_list_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/preview_network_pos_link_challenge_use_case.dart';
import 'package:netsales/features/invoices/domain/entities/invoice_entity.dart';
import 'package:netsales/features/invoices/domain/usecases/get_pos_invoices_use_case.dart';
import 'package:netsales/features/requests/domain/entities/request_entity.dart';
import 'package:netsales/features/requests/domain/usecases/get_requests_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/get_request_status_summary_use_case.dart';
import 'package:netsales/core/services/request_status_change_notifier.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_entity.dart';
import 'package:netsales/features/wallet/domain/usecases/get_pos_wallet_by_network_and_pos_use_case.dart';
import 'package:netsales/features/workspace/presentation/mappers/pos_active_supply_order_mapper.dart';
import 'package:netsales/features/workspace/presentation/mappers/pos_linked_network_option_mapper.dart';
import 'package:netsales/features/workspace/presentation/mappers/pos_workspace_dashboard_mapper.dart';
import 'package:netsales/features/workspace/presentation/mappers/pos_workspace_transaction_mapper.dart';
import 'package:netsales/features/workspace/presentation/models/pos_active_supply_order_view_model.dart';
import 'package:netsales/features/workspace/presentation/models/pos_linked_network_option_view_model.dart';
import 'package:netsales/features/workspace/presentation/models/workspace_transaction_item_view_model.dart';
import 'package:netsales/widgets/dashboard_metrics/dashboard_metrics.dart';

/// Coordinates POS selection, linked supplier selection and dashboard data.
class PosWorkspaceController extends GetxController {
  PosWorkspaceController({
    required this.getMyPosUseCase,
    required this.getPosNetworksListUseCase,
    required this.getPosInvoicesUseCase,
    required this.getRequestsUseCase,
    this.getRequestStatusSummaryUseCase,
    required this.previewNetworkPosLinkChallengeUseCase,
    required this.confirmNetworkPosLinkChallengeUseCase,
    this.getPosWalletByNetworkAndPosUseCase,
  });

  final GetMyPosUseCase getMyPosUseCase;
  final GetPosNetworksListUseCase getPosNetworksListUseCase;
  final GetPosInvoicesUseCase getPosInvoicesUseCase;
  final GetRequestsUseCase getRequestsUseCase;
  final GetRequestStatusSummaryUseCase? getRequestStatusSummaryUseCase;
  final PreviewNetworkPosLinkChallengeUseCase
  previewNetworkPosLinkChallengeUseCase;
  final ConfirmNetworkPosLinkChallengeUseCase
  confirmNetworkPosLinkChallengeUseCase;
  final GetPosWalletByNetworkAndPosUseCase? getPosWalletByNetworkAndPosUseCase;

  final RxInt selectedNavIndex = 0.obs;
  final RxInt selectedMobileNavIndex = 0.obs;
  final RxList<PosEntity> availablePos = <PosEntity>[].obs;
  final Rxn<PosEntity> activePos = Rxn<PosEntity>();
  final RxList<NetworkPosLinkEntity> networkLinks =
      <NetworkPosLinkEntity>[].obs;
  final RxList<NetworkPosLinkEntity> networkPickerResults =
      <NetworkPosLinkEntity>[].obs;
  final Rxn<NetworkPosLinkEntity> selectedNetworkLink =
      Rxn<NetworkPosLinkEntity>();
  final Rxn<PosWalletEntity> activeWallet = Rxn<PosWalletEntity>();
  final RxnInt pendingRequestsCount = RxnInt();

  final RxList<InvoiceEntity> recentInvoices = <InvoiceEntity>[].obs;
  final RxList<RequestEntity> recentRequests = <RequestEntity>[].obs;

  final RxBool isLoadingPos = false.obs;
  final RxBool isLoadingNetworks = false.obs;
  final RxBool isLoadingMoreNetworks = false.obs;
  final RxBool isLoadingRecentData = false.obs;

  final RxnString posError = RxnString();
  final RxnString networksError = RxnString();
  final RxnString recentInvoicesError = RxnString();
  final RxnString recentRequestsError = RxnString();

  final RxnString networkCursor = RxnString();
  final RxBool hasMoreNetworks = false.obs;
  final RxString networkSearchQuery = ''.obs;
  bool _skipNextNetworkSearch = false;
  Worker? _networkSearchWorker;
  Worker? _userProfileWorker;

  int _posGeneration = 0;
  int _posSnapshotRevision = 0;
  int _networkGeneration = 0;
  int _scopedDataGeneration = 0;
  int _pendingRequestSummaryRevision = 0;
  StreamSubscription<void>? _requestStatusSubscription;

  String get userName {
    final name = SessionService.to.currentUser?.userFullName.trim() ?? '';
    return name.isEmpty
        ? '...'
        : '${TextFormatter.twoNames(name)} ${TextFormatter.lastName(name)}';
  }

  String get welcomeGreeting => GreetingFormatter.greeting();
  String get todayFormatted => DateFormatter.fullDate(DateTime.now());
  String get activePosName => activePos.value?.posName ?? '';
  final Rxn<String> userProfileLogo = Rxn<String>();
  String get userInitials => TextFormatter.avatarInitials(userName);

  /// الهوية المرئية لنقطة البيع المعروضة في شريط مساحة العمل
  String? get entityLogo => activePos.value?.posProfileLogoUrl;
  String get entityInitials {
    final name = activePosName.trim();
    return name.isNotEmpty ? TextFormatter.avatarInitials(name) : 'ن';
  }

  EnumPresentation get rolePresentation {
    final user = SessionService.to.currentUser;
    final activePosId = activePos.value?.posId;
    final membership = user?.workspaceMemberships.firstWhereOrNull(
      (item) =>
          item.scope == RoleScope.pos &&
          activePosId != null &&
          item.tenantId == activePosId,
    );
    final rawRoleKey =
        membership?.roleKey ?? user?.role?.roleKey ?? user?.generalRoleKey;
    final serverLabel =
        membership?.roleName ??
        user?.role?.roleName ??
        user?.role?.roleKeyLabel;
    final presentation = EnumPresentationRegistry.resolveRoleKey(
      RoleKey.fromWire(rawRoleKey),
      serverLabel: serverLabel,
    );
    if (presentation.isKnown) return presentation;
    return EnumPresentationRegistry.resolveRoleScope(
      RoleScope.pos,
      serverLabel: serverLabel,
    );
  }

  String get userRole => rolePresentation.label;

  List<DashboardMetricData> get posKpiMetrics =>
      PosWorkspaceDashboardMapper.map(
        wallet: activeWallet.value,
        recentInvoices: recentInvoices,
        recentRequests: recentRequests,
      );

  PosActiveSupplyOrderViewModel? get activeSupplyOrder =>
      PosActiveSupplyOrderMapper.map(recentRequests);

  int? get selectedNetworkPosId => selectedNetworkLink.value?.networkPosId;

  List<PosLinkedNetworkOptionViewModel> get linkedNetworkOptions =>
      PosLinkedNetworkOptionMapper.map(
        links: networkLinks,
        selectedNetworkPosId: selectedNetworkLink.value?.networkPosId,
      );

  List<WorkspaceTransactionItemViewModel> get recentTransactionItems =>
      PosWorkspaceTransactionMapper.map(
        invoices: recentInvoices,
        requests: recentRequests,
        onOpenInvoice: (invoice) => Get.toNamed<void>(
          AppRoutes.purchaseInvoiceDetails,
          arguments: invoice,
        ),
        onOpenRequest: (request) => Get.toNamed<void>(
          AppRoutes.voucherRequestDetails,
          arguments: request,
        ),
      );

  @override
  void onInit() {
    super.onInit();
    _networkSearchWorker = debounce(networkSearchQuery, (_) {
      if (_skipNextNetworkSearch) {
        _skipNextNetworkSearch = false;
        return;
      }
      final posId = activePos.value?.posId;
      if (posId != null) {
        unawaited(loadNetworks(posId, preserveSelection: true));
      }
    }, time: const Duration(milliseconds: 350));
    RequestStatusChangeNotifier.instance.startObservingAppLifecycle();
    _requestStatusSubscription = RequestStatusChangeNotifier.instance.changes
        .listen((_) {
          if (WorkspaceService.to.activeWorkspace == AppWorkspace.pos &&
              activePos.value?.posId != null) {
            unawaited(refreshPendingRequestCount());
          }
        });
    userProfileLogo.value = SessionService.to.currentUser?.userProfileLogo;
    _userProfileWorker = ever(
      SessionService.to.user,
      (user) => userProfileLogo.value = user?.userProfileLogo,
    );
    unawaited(_initializeWorkspace());
  }

  Future<void> _initializeWorkspace() async {
    try {
      if (WorkspaceService.to.activeWorkspace != AppWorkspace.pos) {
        await WorkspaceService.to.setActiveWorkspace(AppWorkspace.pos);
      }
    } catch (error) {
      // Workspace selection is a navigation preference. A storage failure
      // must not prevent loading the server-authorized POS context.
      log(
        '⚠️ [PosWorkspaceController] Could not persist active workspace preference: $error',
      );
    }
    await loadWorkspace();
  }

  Future<void> loadWorkspace() async {
    await loadPosTenants();
    final posId = activePos.value?.posId;
    if (posId != null) {
      await Future.wait([
        loadNetworks(posId),
        refreshPendingRequestCount(posId: posId),
      ]);
    }
  }

  /// Refreshes the active POS object without clearing its selected
  /// Network relationship, recent transactions, or workspace context.
  Future<void> refreshPosSnapshot(int posId) async {
    if (activePos.value?.posId != posId) return;

    final revision = ++_posSnapshotRevision;
    try {
      final refreshedPositions = await getMyPosUseCase();
      if (isClosed ||
          revision != _posSnapshotRevision ||
          activePos.value?.posId != posId) {
        return;
      }

      final refreshedPos = refreshedPositions.firstWhereOrNull(
        (position) => position.posId == posId,
      );
      if (refreshedPos == null) return;

      final existingIndex = availablePos.indexWhere(
        (position) => position.posId == posId,
      );
      if (existingIndex < 0) {
        availablePos.add(refreshedPos);
      } else {
        availablePos[existingIndex] = refreshedPos;
      }
      activePos.value = refreshedPos;
    } catch (error) {
      if (!isClosed &&
          revision == _posSnapshotRevision &&
          activePos.value?.posId == posId) {
        log(
          '⚠️ [PosWorkspaceController] Could not refresh active POS snapshot: $error',
        );
      }
    }
  }

  Future<void> loadPosTenants() async {
    if (isLoadingPos.value) return;
    final generation = ++_posGeneration;
    _invalidatePendingRequestCount();
    isLoadingPos.value = true;
    posError.value = null;
    availablePos.clear();
    activePos.value = null;
    _clearNetworkContext();
    WorkspaceService.to.bindActiveMembership(RoleScope.pos, null);

    try {
      final positions = await getMyPosUseCase();
      if (generation != _posGeneration || isClosed) return;

      availablePos.assignAll(positions);
      final ids = positions
          .map((position) => position.posId)
          .toList(growable: false);
      final selectedId = WorkspaceService.to.resolveWorkspaceActivePosId(ids);
      final selected = selectedId == null
          ? null
          : positions.firstWhereOrNull(
              (position) => position.posId == selectedId,
            );

      activePos.value = selected;
      WorkspaceService.to.bindActiveMembership(RoleScope.pos, selected?.posId);
      if (selected == null) _invalidatePendingRequestCount();

      if (selected == null) {
        await WorkspaceService.to.clearActivePosId();
        return;
      }
      await WorkspaceService.to.saveActivePosId(selected.posId);
    } catch (error) {
      if (generation != _posGeneration || isClosed) return;
      availablePos.clear();
      activePos.value = null;
      _invalidatePendingRequestCount();
      WorkspaceService.to.bindActiveMembership(RoleScope.pos, null);
      _clearNetworkContext();
      posError.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل نقاط البيع المصرح بها.',
      );
    } finally {
      if (generation == _posGeneration && !isClosed) {
        isLoadingPos.value = false;
      }
    }
  }

  Future<void> selectPos(PosEntity pos) async {
    if (!availablePos.any((item) => item.posId == pos.posId)) return;
    if (activePos.value?.posId == pos.posId) return;

    activePos.value = pos;
    _invalidatePendingRequestCount();
    WorkspaceService.to.bindActiveMembership(RoleScope.pos, pos.posId);
    _clearNetworkContext();
    await WorkspaceService.to.saveActivePosId(pos.posId);
    await Future.wait([
      loadNetworks(pos.posId),
      refreshPendingRequestCount(posId: pos.posId),
    ]);
  }

  Future<void> selectPosById(int? posId) async {
    if (posId == null) return;
    final selected = availablePos.firstWhereOrNull(
      (position) => position.posId == posId,
    );
    if (selected != null) await selectPos(selected);
  }

  Future<void> loadNetworks(
    int posId, {
    bool refresh = true,
    bool preserveSelection = false,
  }) async {
    if (activePos.value?.posId != posId) return;
    if (!refresh &&
        (!hasMoreNetworks.value ||
            isLoadingNetworks.value ||
            isLoadingMoreNetworks.value)) {
      return;
    }

    final generation = ++_networkGeneration;
    final previouslySelectedLink = preserveSelection
        ? selectedNetworkLink.value
        : null;
    if (refresh) {
      isLoadingNetworks.value = true;
      isLoadingMoreNetworks.value = false;
      networksError.value = null;
      networkLinks.clear();
      networkPickerResults.clear();
      if (preserveSelection && previouslySelectedLink != null) {
        networkLinks.add(previouslySelectedLink);
        selectedNetworkLink.value = previouslySelectedLink;
      } else {
        selectedNetworkLink.value = null;
        _clearScopedData();
      }
      networkCursor.value = null;
      hasMoreNetworks.value = false;
    } else {
      isLoadingMoreNetworks.value = true;
    }

    try {
      final result = await getPosNetworksListUseCase(
        posId: posId,
        status: true,
        search: networkSearchQuery.value.trim().isEmpty
            ? null
            : networkSearchQuery.value.trim(),
        cursor: refresh ? null : networkCursor.value,
        perPage: 20,
      );
      if (generation != _networkGeneration ||
          activePos.value?.posId != posId ||
          isClosed) {
        return;
      }

      if (refresh) {
        networkPickerResults.assignAll(
          result.items.where((link) => link.status),
        );
      } else {
        final knownPickerIds = networkPickerResults
            .map((link) => link.networkPosId)
            .toSet();
        for (final link in result.items.where((item) => item.status)) {
          if (knownPickerIds.add(link.networkPosId)) {
            networkPickerResults.add(link);
          }
        }
      }

      // A POS may have distinct relationship records for the same network.
      // The relationship ID, not the network ID, identifies a selectable link.
      for (final link in result.items) {
        final existingIndex = networkLinks.indexWhere(
          (existing) => existing.networkPosId == link.networkPosId,
        );
        if (existingIndex < 0) {
          networkLinks.add(link);
        } else {
          networkLinks[existingIndex] = link;
        }
      }
      networkCursor.value = result.nextCursor;
      hasMoreNetworks.value = result.hasMore;

      final selectedLinkId = selectedNetworkLink.value?.networkPosId;
      if (selectedLinkId != null) {
        final refreshedSelection = networkLinks.firstWhereOrNull(
          (link) => link.networkPosId == selectedLinkId && link.status,
        );
        if (refreshedSelection != null) {
          selectedNetworkLink.value = refreshedSelection;
        }
      }

      final savedId = StorageService.instance.getInt(_networkStorageKey(posId));
      final saved = networkLinks.firstWhereOrNull(
        (link) => link.networkPosId == savedId && link.status,
      );
      NetworkPosLinkEntity? initial = saved;
      if (initial == null && !result.hasMore) {
        final activeLinks = networkLinks.where((link) => link.status).toList();
        if (activeLinks.length == 1) initial = activeLinks.single;
      }

      if (selectedNetworkLink.value == null && initial != null) {
        await selectNetwork(initial);
      }
    } catch (error) {
      if (generation != _networkGeneration || isClosed) return;
      networksError.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل الشبكات المرتبطة بنقطة البيع.',
      );
    } finally {
      if (generation == _networkGeneration && !isClosed) {
        isLoadingNetworks.value = false;
        isLoadingMoreNetworks.value = false;
      }
    }
  }

  Future<void> selectNetwork(
    NetworkPosLinkEntity link, {
    bool forceRefresh = false,
  }) async {
    final posId = activePos.value?.posId;
    final authorizedLink = networkLinks.firstWhereOrNull(
      (candidate) =>
          candidate.networkId == link.networkId &&
          candidate.networkPosId == link.networkPosId &&
          candidate.posId == posId &&
          candidate.status,
    );
    if (posId == null || authorizedLink == null) return;

    if (selectedNetworkLink.value?.networkPosId == link.networkPosId &&
        !forceRefresh &&
        isLoadingRecentData.value) {
      return;
    }

    selectedNetworkLink.value = authorizedLink;

    // Start the scoped load immediately so old-network rows are cleared before
    // any persistence await can yield back to the frame scheduler.
    final scopedLoad = loadNetworkScopedData(
      authorizedLink.networkId,
      posId: posId,
      networkPosId: authorizedLink.networkPosId,
    );

    try {
      await StorageService.instance.setInt(
        _networkStorageKey(posId),
        authorizedLink.networkPosId,
      );
    } catch (error) {
      log(
        '⚠️ [PosWorkspaceController] Could not persist linked-network preference: $error',
      );
    }

    await scopedLoad;
  }

  Future<void> selectNetworkLink(int networkPosId) async {
    final link = networkLinks.firstWhereOrNull(
      (candidate) => candidate.networkPosId == networkPosId && candidate.status,
    );
    if (link != null) await selectNetwork(link);
  }

  Future<void> loadNetworkScopedData(
    int networkId, {
    required int posId,
    required int networkPosId,
  }) async {
    final generation = ++_scopedDataGeneration;
    recentInvoices.clear();
    recentRequests.clear();
    recentInvoicesError.value = null;
    recentRequestsError.value = null;
    isLoadingRecentData.value = true;

    Future<void> loadInvoices() async {
      try {
        final result = await getPosInvoicesUseCase(
          posId: posId,
          networkId: networkId,
          perPage: 5,
        );
        if (generation == _scopedDataGeneration &&
            activePos.value?.posId == posId &&
            selectedNetworkLink.value?.networkPosId == networkPosId &&
            !isClosed) {
          recentInvoices.assignAll(result.items);
        }
      } catch (error) {
        if (generation == _scopedDataGeneration && !isClosed) {
          recentInvoicesError.value = AppException.sanitizeMessage(
            error,
            fallback: 'تعذر تحميل فواتير الشبكة المحددة.',
          );
        }
      }
    }

    Future<void> loadRequests() async {
      try {
        final result = await getRequestsUseCase(
          posId: posId,
          networkId: networkId,
          perPage: 5,
        );
        if (generation == _scopedDataGeneration &&
            activePos.value?.posId == posId &&
            selectedNetworkLink.value?.networkPosId == networkPosId &&
            !isClosed) {
          recentRequests.assignAll(result.items);
        }
      } catch (error) {
        if (generation == _scopedDataGeneration && !isClosed) {
          recentRequestsError.value = AppException.sanitizeMessage(
            error,
            fallback: 'تعذر تحميل طلبات الشبكة المحددة.',
          );
        }
      }
    }

    Future<void> loadWallet() async {
      if (getPosWalletByNetworkAndPosUseCase == null) return;
      try {
        final wallet = await getPosWalletByNetworkAndPosUseCase!(
          networkId: networkId,
          posId: posId,
        );
        if (generation == _scopedDataGeneration &&
            activePos.value?.posId == posId &&
            selectedNetworkLink.value?.networkPosId == networkPosId &&
            !isClosed) {
          activeWallet.value = wallet;
        }
      } catch (error) {
        log('⚠️ [PosWorkspaceController] Could not load POS wallet: $error');
      }
    }

    try {
      await Future.wait<void>([loadInvoices(), loadRequests(), loadWallet()]);
    } finally {
      if (generation == _scopedDataGeneration && !isClosed) {
        isLoadingRecentData.value = false;
      }
    }
  }

  @override
  void onClose() {
    _networkSearchWorker?.dispose();
    _userProfileWorker?.dispose();
    _posGeneration++;
    _posSnapshotRevision++;
    _networkGeneration++;
    _scopedDataGeneration++;
    _pendingRequestSummaryRevision++;
    unawaited(_requestStatusSubscription?.cancel());
    super.onClose();
  }

  Future<void> refreshPendingRequestCount({int? posId}) async {
    final targetPosId = posId ?? activePos.value?.posId;
    if (targetPosId == null) {
      _invalidatePendingRequestCount();
      return;
    }

    final revision = ++_pendingRequestSummaryRevision;
    try {
      final summary = await getRequestStatusSummaryUseCase?.call(
        posId: targetPosId,
      );
      if (summary == null) return;
      if (revision != _pendingRequestSummaryRevision ||
          activePos.value?.posId != targetPosId ||
          isClosed) {
        return;
      }
      pendingRequestsCount.value = summary.pending;
    } catch (_) {
      // Preserve the last confirmed count for the same active POS on failure.
    }
  }

  void _invalidatePendingRequestCount() {
    _pendingRequestSummaryRevision++;
    pendingRequestsCount.value = null;
  }

  Future<void> retryNetworks() async {
    final posId = activePos.value?.posId;
    if (posId != null) await loadNetworks(posId);
  }

  void onNetworkSearchChanged(String value) {
    networkSearchQuery.value = value.trim();
  }

  Future<void> loadMoreNetworks() async {
    final posId = activePos.value?.posId;
    if (posId != null) {
      await loadNetworks(posId, refresh: false, preserveSelection: true);
    }
  }

  Future<void> retryScopedData() async {
    final posId = activePos.value?.posId;
    final selectedLink = selectedNetworkLink.value;
    if (posId != null && selectedLink != null) {
      await loadNetworkScopedData(
        selectedLink.networkId,
        posId: posId,
        networkPosId: selectedLink.networkPosId,
      );
    }
  }

  String _networkStorageKey(int posId) =>
      '${StorageKeys.activePosNetworkPrefix}_${SessionService.to.currentUser?.userId ?? 0}_$posId';

  void _clearScopedData() {
    ++_scopedDataGeneration;
    recentInvoices.clear();
    recentRequests.clear();
    activeWallet.value = null;
    recentInvoicesError.value = null;
    recentRequestsError.value = null;
    isLoadingRecentData.value = false;
  }

  void _clearNetworkContext() {
    ++_networkGeneration;
    networkLinks.clear();
    networkPickerResults.clear();
    selectedNetworkLink.value = null;
    networkCursor.value = null;
    if (networkSearchQuery.value.isNotEmpty) {
      _skipNextNetworkSearch = true;
      networkSearchQuery.value = '';
    }
    hasMoreNetworks.value = false;
    isLoadingNetworks.value = false;
    isLoadingMoreNetworks.value = false;
    networksError.value = null;
    _clearScopedData();
  }

  Future<NetworkPosLinkPreviewEntity> previewNetworkLinkChallenge({
    required String payload,
    required int posId,
    required String posUuid,
  }) {
    if (activePos.value?.posId != posId ||
        activePos.value?.posUuid != posUuid) {
      throw const AppException(
        'تغيرت نقطة البيع النشطة. أعد بدء عملية ربط الشبكة.',
      );
    }

    return previewNetworkPosLinkChallengeUseCase(
      payload: payload,
      posUuid: posUuid,
    );
  }

  Future<bool> confirmNetworkLinkChallenge({
    required String challengeUuid,
    required int posId,
    required String posUuid,
  }) async {
    if (activePos.value?.posId != posId ||
        activePos.value?.posUuid != posUuid) {
      throw const AppException(
        'تغيرت نقطة البيع النشطة. أعد بدء عملية ربط الشبكة.',
      );
    }

    final newLink = await confirmNetworkPosLinkChallengeUseCase(
      challengeUuid: challengeUuid,
      posUuid: posUuid,
    );

    if (newLink.posId != posId) {
      throw const AppException(
        'لم تتطابق نقطة البيع في استجابة ربط الشبكة مع الطلب.',
      );
    }

    // The challenge is bound to the POS captured when scanning started.
    // If the user switched POS while the request was in flight, the server
    // confirmation may succeed, but its relationship must not contaminate the
    // newly selected POS state or persisted network preference.
    if (activePos.value?.posId != posId) return true;

    final existingIndex = networkLinks.indexWhere(
      (link) => link.networkPosId == newLink.networkPosId,
    );
    if (existingIndex < 0) {
      networkLinks.insert(0, newLink);
    } else {
      networkLinks[existingIndex] = newLink;
    }
    await selectNetwork(newLink, forceRefresh: true);
    return true;
  }

  void openNewProcurementOrder() =>
      Get.toNamed<void>(AppRoutes.newProcurementOrder);

  void openPurchaseInvoices() => onNavItemSelected(2);

  void openWalletStatement() => Get.toNamed<void>(AppRoutes.posWalletStatement);

  void onMetricTap(String id) {
    switch (id) {
      case 'today_procurement':
        openPurchaseInvoices();
      case 'wallet':
        openWalletStatement();
      case 'active_orders':
        final order = activeSupplyOrder;
        if (order != null) {
          openProcurementOrder(order.request);
        }
    }
  }

  void openProcurementOrder(RequestEntity request) =>
      Get.toNamed<void>(AppRoutes.voucherRequestDetails, arguments: request);

  void onNavItemSelected(int index) {
    if (index < 0) return;
    selectedNavIndex.value = index;
    selectedMobileNavIndex.value = index < 4 ? index : -1;
  }

  bool get canViewMembers =>
      PermissionService.to.can(AppPermissions.posMembersView);

  Future<bool> handleBackFallback() async {
    if (selectedMobileNavIndex.value != 0 || selectedNavIndex.value != 0) {
      onNavItemSelected(0);
      return false;
    }
    return true;
  }

  void openProfile() => onNavItemSelected(3);
  void openActivePosDetails() {
    final posId = activePos.value?.posId;
    if (posId == null || posId <= 0) return;

    Get.toNamed<bool?>(
      AppRoutes.posEntityDetails.replaceFirst(':id', posId.toString()),
    );
  }

  void openTeamManagement() {
    if (canViewMembers) onNavItemSelected(4);
  }

  void openOperationalReports() => onNavItemSelected(canViewMembers ? 5 : 4);

  void openLinkedNetworks() => onNavItemSelected(canViewMembers ? 7 : 6);
}
