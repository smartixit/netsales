import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/enums/app_workspace.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/enums/role_key.dart';
import 'package:netsales/core/enums/role_scope.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/presentation/enums/enum_presentation.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/session_service.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/services/workspace_service.dart';
import 'package:netsales/core/services/request_status_change_notifier.dart';
import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/core/utils/greeting_formatter.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_networks_use_case.dart';
import 'package:netsales/features/workspace/domain/entities/network_workspace_overview_entity.dart';
import 'package:netsales/features/workspace/domain/usecases/get_network_workspace_overview_use_case.dart';
import 'package:netsales/features/workspace/presentation/mappers/network_workspace_dashboard_mapper.dart';
import 'package:netsales/features/workspace/presentation/mappers/network_workspace_transaction_mapper.dart';
import 'package:netsales/features/workspace/presentation/models/network_workspace_dashboard_view_model.dart';
import 'package:netsales/features/workspace/presentation/models/workspace_transaction_item_view_model.dart';
import 'package:netsales/widgets/charts/charting.dart';

class NetworkWorkspaceController extends GetxController {
  NetworkWorkspaceController({
    required this.getMyNetworksUseCase,
    required this.getOverviewUseCase,
  });

  final GetMyNetworksUseCase getMyNetworksUseCase;
  final GetNetworkWorkspaceOverviewUseCase getOverviewUseCase;

  final RxInt selectedNavIndex = 0.obs;
  final RxInt selectedMobileNavIndex = 0.obs;
  final RxList<NetworkEntity> networks = <NetworkEntity>[].obs;
  final RxnInt selectedNetworkId = RxnInt();
  final Rxn<NetworkWorkspaceOverviewEntity> overview =
      Rxn<NetworkWorkspaceOverviewEntity>();
  final RxBool isLoadingNetworks = false.obs;
  final RxBool isLoadingOverview = false.obs;
  final RxnString networksError = RxnString();
  final RxnString overviewError = RxnString();
  final RxString selectedPeriod = '30d'.obs;
  final RxInt chartViewMode = 0.obs;
  final Rxn<DateTime> customFromDate = Rxn<DateTime>();
  final Rxn<DateTime> customToDate = Rxn<DateTime>();

  List<AnalyticsDatePresetOption> get chartDatePresets => const [
    AnalyticsDatePresetOption(
      id: '7d',
      label: 'آخر 7 أيام',
      icon: Icons.today_rounded,
    ),
    AnalyticsDatePresetOption(
      id: '30d',
      label: 'آخر 30 يوماً',
      icon: Icons.calendar_view_month_rounded,
    ),
    AnalyticsDatePresetOption(
      id: '90d',
      label: 'آخر 3 أشهر',
      icon: Icons.timelapse_rounded,
    ),
    AnalyticsDatePresetOption(
      id: '6m',
      label: 'آخر 6 أشهر',
      icon: Icons.date_range_rounded,
    ),
    AnalyticsDatePresetOption(
      id: 'this_year',
      label: 'هذا العام',
      icon: Icons.calendar_today_rounded,
    ),
    AnalyticsDatePresetOption(
      id: '12m',
      label: 'آخر سنة',
      icon: Icons.history_rounded,
    ),
    AnalyticsDatePresetOption(
      id: 'custom',
      label: 'فترة مخصصة',
      icon: Icons.tune_rounded,
      isCustomRange: true,
    ),
  ];

  bool get isCustomChartFilterActive =>
      selectedPeriod.value == 'custom' || selectedPeriod.value != '30d';

  String get activeChartFilterLabel {
    if (selectedPeriod.value == 'custom' &&
        customFromDate.value != null &&
        customToDate.value != null) {
      return 'من ${DateFormatter.date(customFromDate.value!)} إلى ${DateFormatter.date(customToDate.value!)}';
    }
    final match = chartDatePresets.firstWhereOrNull(
      (item) => item.id == selectedPeriod.value,
    );
    return match != null ? 'الفترة: ${match.label}' : '';
  }

  int _revision = 0;
  int _entitySnapshotRevision = 0;
  StreamSubscription<void>? _requestStatusSubscription;

  NetworkEntity? get selectedNetwork => networks.firstWhereOrNull(
    (network) => network.networkId == selectedNetworkId.value,
  );

  String get activeNetworkName => selectedNetwork?.networkName ?? '';

  String get userName {
    final name = SessionService.to.currentUser?.userFullName.trim() ?? '';
    return name.isEmpty
        ? '...'
        : '${TextFormatter.twoNames(name)} ${TextFormatter.lastName(name)}';
  }

  EnumPresentation get rolePresentation {
    final user = SessionService.to.currentUser;
    final activeNetworkId = selectedNetworkId.value;
    final membership = user?.workspaceMemberships.firstWhereOrNull(
      (item) =>
          item.scope == RoleScope.network &&
          activeNetworkId != null &&
          item.tenantId == activeNetworkId,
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
      RoleScope.network,
      serverLabel: serverLabel,
    );
  }

  String get userRole => rolePresentation.label;
  String get welcomeGreeting => GreetingFormatter.greeting();
  String get todayFormatted => DateFormatter.fullDate(DateTime.now());
  final Rxn<String> userProfileLogo = Rxn<String>();
  String get userInitials => TextFormatter.avatarInitials(userName);

  /// الهوية المرئية للمنشأة/الشبكة المعروضة في شريط مساحة العمل
  String? get entityLogo => selectedNetwork?.networkProfileLogoUrl;
  String get entityInitials {
    final name = activeNetworkName.trim();
    return name.isNotEmpty ? TextFormatter.avatarInitials(name) : 'ش';
  }

  NetworkWorkspaceDashboardViewModel get dashboardViewModel =>
      NetworkWorkspaceDashboardMapper.map(overview.value);

  int? get pendingRequestsCount => dashboardViewModel.pendingRequestsCount;

  List<WorkspaceTransactionItemViewModel> get recentPendingOrderItems =>
      NetworkWorkspaceTransactionMapper.mapPendingRequests(
        overview.value?.recentPendingRequests ?? const [],
        onOpenRequest: (requestId) => Get.toNamed<void>(
          AppRoutes.voucherRequestDetails,
          arguments: requestId,
        ),
      );

  @override
  void onInit() {
    super.onInit();
    RequestStatusChangeNotifier.instance.startObservingAppLifecycle();
    _requestStatusSubscription = RequestStatusChangeNotifier.instance.changes
        .listen((_) {
          if (WorkspaceService.to.activeWorkspace == AppWorkspace.network &&
              selectedNetworkId.value != null) {
            unawaited(loadOverview());
          }
        });
    userProfileLogo.value = SessionService.to.currentUser?.userProfileLogo;
    ever(
      SessionService.to.user,
      (user) => userProfileLogo.value = user?.userProfileLogo,
    );
    unawaited(_initializeWorkspace());
  }

  Future<void> _initializeWorkspace() async {
    try {
      if (WorkspaceService.to.activeWorkspace != AppWorkspace.network) {
        await WorkspaceService.to.setActiveWorkspace(AppWorkspace.network);
      }
    } catch (error) {
      // Workspace selection is a local navigation preference. A storage
      // failure must not prevent loading the server-authorized network scope.
      log(
        '⚠️ [NetworkWorkspaceController] Could not persist active workspace preference: $error',
      );
    }
    await loadWorkspace();
  }

  @override
  void onClose() {
    _revision++;
    _entitySnapshotRevision++;
    unawaited(_requestStatusSubscription?.cancel());
    super.onClose();
  }

  bool get canManageBilling =>
      PermissionService.to.hasRole(AppRoles.networkOwner);

  void openBilling() {
    if (!canManageBilling || selectedNetworkId.value == null) return;
    Get.toNamed<void>(AppRoutes.networkBillingWorkspace);
  }

  void openPackagesCatalog() =>
      Get.toNamed<void>(AppRoutes.voucherPackagesCatalog);

  void openCreateSaleInvoice() =>
      Get.toNamed<void>(AppRoutes.networkCreateSaleInvoice);

  void openWalletStatement() =>
      Get.toNamed<void>(AppRoutes.networkWalletStatement);

  void onMetricTap(String id) {
    switch (id) {
      case 'today_sales' || 'sales':
        openWholesaleInvoices();
      case 'wallet':
        openWalletStatement();
      case 'requests':
        onNavItemSelected(1);
      case 'pos':
        onNavItemSelected(2);
      case 'packages':
        openPackagesCatalog();
    }
  }

  void onNavItemSelected(int index) {
    if (index < 0) return;
    selectedNavIndex.value = index;
    selectedMobileNavIndex.value = index < 4 ? index : -1;
  }

  void openProfile() => onNavItemSelected(3);
  void openActiveNetworkDetails() {
    final networkId = selectedNetwork?.networkId;
    if (networkId == null || networkId <= 0) return;

    Get.toNamed<bool?>(
      AppRoutes.networkEntityDetails.replaceFirst(
        ':id',
        networkId.toString(),
      ),
    );
  }
  void openWholesaleInvoices() => onNavItemSelected(5);
  void openOperatingExpenses() => onNavItemSelected(6);

  void openTeamManagement() {
    if (canViewMembers) onNavItemSelected(7);
  }

  void openOperationalReports() => onNavItemSelected(canViewMembers ? 8 : 7);

  /// Refreshes only the active Network object after an edit.
  /// The selected tenant and its already-loaded overview remain untouched.
  Future<void> refreshNetworkSnapshot(int networkId) async {
    if (selectedNetworkId.value != networkId) return;

    final revision = ++_entitySnapshotRevision;
    try {
      final refreshedNetworks = await getMyNetworksUseCase();
      if (isClosed ||
          revision != _entitySnapshotRevision ||
          selectedNetworkId.value != networkId) {
        return;
      }

      final refreshedNetwork = refreshedNetworks.firstWhereOrNull(
        (network) => network.networkId == networkId,
      );
      if (refreshedNetwork == null) return;

      final existingIndex = networks.indexWhere(
        (network) => network.networkId == networkId,
      );
      if (existingIndex < 0) {
        networks.add(refreshedNetwork);
      } else {
        networks[existingIndex] = refreshedNetwork;
      }
    } catch (error) {
      if (!isClosed &&
          revision == _entitySnapshotRevision &&
          selectedNetworkId.value == networkId) {
        log(
          '⚠️ [NetworkWorkspaceController] Could not refresh active Network snapshot: $error',
        );
      }
    }
  }

  Future<void> loadWorkspace() async {
    final revision = ++_revision;
    isLoadingNetworks.value = true;
    networksError.value = null;
    overviewError.value = null;
    isLoadingOverview.value = true;
    networks.clear();
    overview.value = null;
    selectedNetworkId.value = null;
    WorkspaceService.to.bindActiveMembership(RoleScope.network, null);

    try {
      final result = await getMyNetworksUseCase();
      if (revision != _revision || isClosed) return;

      networks.assignAll(result);
      final ids = result
          .map((network) => network.networkId)
          .toList(growable: false);
      final selectedId = WorkspaceService.to.resolveWorkspaceActiveNetworkId(
        ids,
      );
      selectedNetworkId.value = selectedId;
      WorkspaceService.to.bindActiveMembership(RoleScope.network, selectedId);

      if (selectedId == null) {
        await WorkspaceService.to.clearActiveNetworkId();
        return;
      }

      await WorkspaceService.to.saveActiveNetworkId(selectedId);
      await loadOverview(revision: revision);
    } catch (error) {
      if (revision != _revision || isClosed) return;
      networks.clear();
      selectedNetworkId.value = null;
      WorkspaceService.to.bindActiveMembership(RoleScope.network, null);
      overview.value = null;
      networksError.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل الشبكات المصرح بها.',
      );
    } finally {
      if (revision == _revision && !isClosed) {
        isLoadingNetworks.value = false;
      }
    }
  }

  Future<void> loadOverview({int? revision, bool clearOverview = false}) async {
    final requestRevision = revision ?? ++_revision;
    final networkId = selectedNetworkId.value;
    if (networkId == null) {
      overview.value = null;
      overviewError.value = null;
      // isLoadingOverview.value = false;
      return;
    }

    isLoadingOverview.value = true;
    overviewError.value = null;
    if (clearOverview) {
      overview.value = null;
    }
    try {
      final result = await getOverviewUseCase(
        networkId,
        period: selectedPeriod.value,
        from: selectedPeriod.value == 'custom' && customFromDate.value != null
            ? DateFormatter.iso(customFromDate.value!)
            : null,
        to: selectedPeriod.value == 'custom' && customToDate.value != null
            ? DateFormatter.iso(customToDate.value!)
            : null,
      );
      if (requestRevision != _revision || isClosed) return;
      if (result.networkId != networkId) {
        throw const FormatException(
          'أعاد الخادم ملخص شبكة لا تطابق الشبكة المحددة.',
        );
      }
      overview.value = result;
    } catch (error) {
      if (requestRevision != _revision || isClosed) return;
      overview.value = null;
      overviewError.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل مؤشرات الشبكة المحددة.',
      );
    } finally {
      if (requestRevision == _revision && !isClosed) {
        isLoadingOverview.value = false;
      }
    }
  }

  Future<void> selectNetwork(int? networkId) async {
    if (networkId == null || networkId == selectedNetworkId.value) return;
    final isAuthorized = networks.any(
      (network) => network.networkId == networkId,
    );
    if (!isAuthorized) return;

    final revision = ++_revision;
    selectedNetworkId.value = networkId;
    WorkspaceService.to.bindActiveMembership(RoleScope.network, networkId);
    overview.value = null;
    overviewError.value = null;
    isLoadingOverview.value = true;
    await WorkspaceService.to.saveActiveNetworkId(networkId);
    await loadOverview(revision: revision, clearOverview: true);
  }

  void setChartViewMode(int mode) {
    chartViewMode.value = mode;
  }

  Future<void> selectPeriod(String period) async {
    if (selectedPeriod.value == period) return;
    selectedPeriod.value = period;
    if (period != 'custom') {
      customFromDate.value = null;
      customToDate.value = null;
    }
    await loadOverview(clearOverview: false);
  }

  Future<void> selectCustomChartRange(DateTime from, DateTime to) async {
    customFromDate.value = from;
    customToDate.value = to;
    selectedPeriod.value = 'custom';
    await loadOverview(clearOverview: false);
  }

  Future<void> resetChartFilter() async {
    customFromDate.value = null;
    customToDate.value = null;
    selectedPeriod.value = '30d';
    await loadOverview(clearOverview: false);
  }

  bool get canViewMembers =>
      PermissionService.to.can(AppPermissions.networkMembersView);

  Future<bool> handleBackFallback() async {
    if (selectedMobileNavIndex.value != 0 || selectedNavIndex.value != 0) {
      onNavItemSelected(0);
      return false;
    }
    return true;
  }

  Future<void> retryNetworks() => loadWorkspace();

  Future<void> retryOverview() => loadOverview();
}
