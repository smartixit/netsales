import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/enums/role_scope.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/features/catalog/domain/entities/package_entity.dart';
import 'package:netsales/features/catalog/domain/repositories/package_catalog_repository.dart';
import 'package:netsales/features/catalog/domain/usecases/get_packages_use_case.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/domain/repositories/commercial_repository.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_networks_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_my_pos_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_pos_page_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_pos_networks_list_use_case.dart';
import 'package:netsales/features/requests/domain/entities/request_entity.dart';
import 'package:netsales/features/requests/domain/entities/request_approval_result_entity.dart';
import 'package:netsales/features/invoices/domain/entities/invoice_entity.dart';
import 'package:netsales/features/requests/domain/entities/request_modification_line_entity.dart';
import 'package:netsales/features/requests/domain/entities/request_modification_preview_entity.dart';
import 'package:netsales/features/requests/domain/entities/request_modification_preview_item_entity.dart';
import 'package:netsales/features/requests/domain/entities/request_status_summary_entity.dart';
import 'package:netsales/features/requests/domain/repositories/request_repository.dart';
import 'package:netsales/features/requests/domain/usecases/approve_request_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/cancel_request_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/delete_request_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/create_request_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/get_requests_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/get_request_details_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/preview_request_modification_use_case.dart';
import 'package:netsales/features/requests/domain/usecases/reject_request_use_case.dart';
import 'package:netsales/features/requests/presentation/controllers/network_procurement_review_controller.dart';
import 'package:netsales/features/requests/presentation/controllers/pos_new_procurement_order_controller.dart';
import 'package:netsales/features/requests/presentation/controllers/pos_procurement_orders_controller.dart';

class MockRequestRepository implements RequestRepository {
  List<RequestEntity> items;
  bool shouldThrow = false;
  int approvalCalls = 0;
  int rejectionCalls = 0;
  int cancelCalls = 0;
  int deleteCalls = 0;
  int requestSummaryCalls = 0;
  int? lastRequestedNetworkId;

  MockRequestRepository(this.items);

  @override
  Future<RequestStatusSummaryEntity> getRequestStatusSummary({
    int? networkId,
    int? posId,
  }) async {
    requestSummaryCalls++;
    final filtered = items.where((r) {
      if (networkId != null && r.networkId != networkId) return false;
      if (posId != null && r.posId != posId) return false;
      return true;
    }).toList();

    return RequestStatusSummaryEntity(
      total: filtered.length,
      pending: filtered.where((r) => r.isPending).length,
      approved: filtered.where((r) => r.isApproved).length,
      rejected: filtered.where((r) => r.isRejected).length,
      cancelled: filtered.where((r) => r.isCancelled).length,
    );
  }

  @override
  Future<PaginatedList<RequestEntity>> getRequests({
    int? networkId,
    int? posId,
    String? status,
    String? search,
    String? cursor,
    int? perPage,
  }) async {
    lastRequestedNetworkId = networkId;
    if (shouldThrow) {
      throw const AppException('فشل الاتصال بالخادم', code: '500');
    }

    final filtered = items.where((r) {
      if (networkId != null && r.networkId != networkId) return false;
      if (posId != null && r.posId != posId) return false;
      if (status != null && status.isNotEmpty && r.statusRaw != status) {
        return false;
      }
      return true;
    }).toList();

    return PaginatedList<RequestEntity>(
      items: filtered,
      nextCursor: cursor == null && filtered.isNotEmpty
          ? 'cursor_page_2'
          : null,
    );
  }

  @override
  Future<RequestEntity> getRequestDetails(int requestId) async {
    return items.firstWhere((r) => r.requestId == requestId);
  }

  @override
  Future<RequestEntity> createRequest(
    Map<String, dynamic> data, {
    String? idempotencyKey,
  }) async {
    final req = RequestEntity(
      requestId: items.length + 1,
      networkId: data['network_id'] as int,
      posId: data['pos_id'] as int,
      saleTypeRaw: data['sale_type'] as String? ?? 'CASH',
      requestTotalAmount: 2000.0,
      statusRaw: 'PENDING',
      statusLabel: 'قيد الانتظار',
    );
    items.insert(0, req);
    return req;
  }

  @override
  Future<RequestEntity> cancelRequest(int requestId) async {
    cancelCalls++;
    final index = items.indexWhere((r) => r.requestId == requestId);
    final existing = items[index];
    final updated = RequestEntity(
      requestId: existing.requestId,
      networkId: existing.networkId,
      posId: existing.posId,
      saleTypeRaw: existing.saleTypeRaw,
      requestTotalAmount: existing.requestTotalAmount,
      statusRaw: 'CANCELLED',
      statusLabel: 'ملغي',
    );
    items[index] = updated;
    return updated;
  }

  @override
  Future<RequestModificationPreviewEntity> previewRequestModification(
    int requestId,
    List<RequestModificationLineEntity> items,
  ) async {
    throw UnimplementedError(
      'This test mock does not configure request modification previews.',
    );
  }

  @override
  Future<RequestApprovalResultEntity> approveRequest(
    int requestId, {
    String? requestNote,
    List<RequestModificationLineEntity>? items,
    double? paidAmount,
  }) async {
    approvalCalls++;
    final index = this.items.indexWhere((r) => r.requestId == requestId);
    final existing = this.items[index];
    final updated = RequestEntity(
      requestId: existing.requestId,
      networkId: existing.networkId,
      posId: existing.posId,
      saleTypeRaw: existing.saleTypeRaw,
      requestTotalAmount: existing.requestTotalAmount,
      statusRaw: 'APPROVED',
      statusLabel: 'تمت الموافقة',
      invoiceId: 777,
    );
    this.items[index] = updated;
    return RequestApprovalResultEntity(
      request: updated,
      invoice: InvoiceEntity(
        invoiceId: 777,
        networkId: updated.networkId,
        posId: updated.posId,
        requestId: updated.requestId,
        invoiceTotalAmount: updated.requestTotalAmount,
        paidAmount: updated.requestTotalAmount,
        remainingAmount: 0,
        paymentStatusRaw: 'PAID',
        isFullyPaid: true,
      ),
    );
  }

  @override
  Future<RequestEntity> rejectRequest(
    int requestId,
    String rejectionReason,
  ) async {
    rejectionCalls++;
    final index = items.indexWhere((r) => r.requestId == requestId);
    final existing = items[index];
    final updated = RequestEntity(
      requestId: existing.requestId,
      networkId: existing.networkId,
      posId: existing.posId,
      saleTypeRaw: existing.saleTypeRaw,
      requestTotalAmount: existing.requestTotalAmount,
      statusRaw: 'REJECTED',
      statusLabel: 'مرفوض',
      requestNote: rejectionReason,
    );
    items[index] = updated;
    return updated;
  }

  @override
  Future<RequestEntity> updateRequest(
    int requestId,
    Map<String, dynamic> data,
  ) async {
    final index = items.indexWhere((r) => r.requestId == requestId);
    if (index != -1) {
      final existing = items[index];
      final updated = RequestEntity(
        requestId: existing.requestId,
        networkId: existing.networkId,
        posId: existing.posId,
        requestUuid: existing.requestUuid,
        saleTypeRaw: data['sale_type'] as String? ?? existing.saleTypeRaw,
        requestTotalAmount: existing.requestTotalAmount,
        statusRaw: existing.statusRaw,
        statusLabel: existing.statusLabel,
        requestNote: data['request_note'] as String? ?? existing.requestNote,
      );
      items[index] = updated;
      return updated;
    }
    throw const AppException('Request not found', code: '404');
  }

  @override
  Future<bool> deleteRequest(int requestId) async {
    deleteCalls++;
    items.removeWhere((r) => r.requestId == requestId);
    return true;
  }
}

class MockCommercialRepository implements CommercialRepository {
  final List<PosEntity> posList;
  final List<NetworkPosLinkEntity> links;
  final List<NetworkEntity> networks;
  final networkListRequests =
      <({String? search, String? cursor, int? perPage})>[];
  final posPageRequests = <({String? search, String? cursor, int perPage})>[];
  String? nextNetworkCursor;
  String? nextPosCursor;

  MockCommercialRepository({
    this.posList = const [],
    this.links = const [],
    this.networks = const [],
  });

  @override
  Future<List<PosEntity>> getMyPos() async => posList;

  @override
  Future<PaginatedList<PosEntity>> getPosPage({
    String? search,
    String? status,
    String? cursor,
    int perPage = 15,
  }) async {
    posPageRequests.add((search: search, cursor: cursor, perPage: perPage));
    final normalized = search?.trim().toLowerCase() ?? '';
    final filtered = normalized.isEmpty
        ? posList
        : posList
              .where((pos) => pos.posName.toLowerCase().contains(normalized))
              .toList(growable: false);
    return PaginatedList<PosEntity>(
      items: filtered,
      nextCursor: cursor == null ? nextPosCursor : null,
    );
  }

  @override
  Future<List<NetworkEntity>> getMyNetworks() async => networks;

  @override
  Future<PaginatedList<NetworkPosLinkEntity>> getPosNetworksList({
    required int posId,
    bool? status,
    String? search,
    String? cursor,
    int? perPage,
  }) async {
    networkListRequests.add((search: search, cursor: cursor, perPage: perPage));
    return PaginatedList<NetworkPosLinkEntity>(
      items: links,
      nextCursor: cursor == null ? nextNetworkCursor : null,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockPackageCatalogRepository implements PackageCatalogRepository {
  final List<PackageEntity> packages;
  String? lastSearch;
  int getPackagesCalls = 0;

  MockPackageCatalogRepository(this.packages);

  @override
  Future<PaginatedList<PackageEntity>> getPackages({
    int? networkId,
    int? posId,
    bool? status,
    String? search,
    String? cursor,
    int? perPage,
    List<int>? packageIds,
  }) async {
    getPackagesCalls++;
    lastSearch = search;
    final scopedPackages = packageIds == null
        ? packages
        : packages
              .where((package) => packageIds.contains(package.packageId))
              .toList();
    final filtered = search == null || search.isEmpty
        ? scopedPackages
        : scopedPackages
              .where((package) => package.packageName.contains(search))
              .toList(growable: false);
    return PaginatedList<PackageEntity>(items: filtered);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final sampleRequest1 = const RequestEntity(
    requestId: 1,
    networkId: 10,
    posId: 20,
    saleTypeRaw: 'CASH',
    requestTotalAmount: 5000.0,
    statusRaw: 'PENDING',
    statusLabel: 'قيد الانتظار',
  );

  final sampleRequest2 = const RequestEntity(
    requestId: 2,
    networkId: 10,
    posId: 20,
    saleTypeRaw: 'CREDIT',
    requestTotalAmount: 8000.0,
    statusRaw: 'APPROVED',
    statusLabel: 'تمت الموافقة',
  );

  final samplePos = const PosEntity(
    posId: 20,
    ownerId: 1,
    posUuid: 'pos-uuid-999',
    posName: 'نقطة الأمانة',
    posPhoneNumber: '777111222',
  );

  final sampleNetwork = const NetworkEntity(
    networkId: 10,
    ownerId: 2,
    networkName: 'شبكة يمن نت',
    networkPhoneNumber: '777333444',
  );

  final sampleLink = NetworkPosLinkEntity(
    networkPosId: 1,
    networkId: 10,
    posId: 20,
    status: true,
    network: sampleNetwork,
  );

  final samplePackage = const PackageEntity(
    packageId: 5,
    networkId: 10,
    packageName: 'باقة الذهب 10G',
    packageBalance: 1024,
    packageVoucherCount: 100,
    packageVoucherPrice: 1500.0,
    packageDefaultCashDiscount: 5.0,
    packageDefaultCreditDiscount: 2.0,
    cashDiscountAmount: 75.0,
    creditDiscountAmount: 30.0,
    effectiveCashPrice: 1425.0,
    effectiveCreditPrice: 1470.0,
    status: true,
  );

  group('POS Procurement Collection and Form Controller Tests (M6.1)', () {
    late MockRequestRepository mockRequestRepo;
    late MockCommercialRepository mockCommercialRepo;
    late MockPackageCatalogRepository mockPackageRepo;
    late PosNewProcurementOrderController controller;
    late PosProcurementOrdersController ordersController;

    setUp(() {
      PermissionService.instance.setWorkspaceContext(
        scope: RoleScope.pos,
        tenantId: 10,
        roleKey: 'POS_AGENT',
        permissions: [
          AppPermissions.requestsCreate,
          AppPermissions.requestsEdit,
          AppPermissions.requestsCancel,
          AppPermissions.requestsDelete,
        ],
      );
      mockRequestRepo = MockRequestRepository([sampleRequest1, sampleRequest2]);
      mockCommercialRepo = MockCommercialRepository(
        posList: [samplePos],
        links: [sampleLink],
      );
      mockPackageRepo = MockPackageCatalogRepository([samplePackage]);

      ordersController = PosProcurementOrdersController(
        getRequestsUseCase: GetRequestsUseCase(mockRequestRepo),
        getMyPosUseCase: GetMyPosUseCase(mockCommercialRepo),
        cancelRequestUseCase: CancelRequestUseCase(mockRequestRepo),
        deleteRequestUseCase: DeleteRequestUseCase(mockRequestRepo),
      );
      ordersController.onInit();

      controller = PosNewProcurementOrderController(
        createRequestUseCase: CreateRequestUseCase(mockRequestRepo),
        getPosPageUseCase: GetPosPageUseCase(mockCommercialRepo),
        getPosNetworksListUseCase: GetPosNetworksListUseCase(
          mockCommercialRepo,
        ),
        getPackagesUseCase: GetPackagesUseCase(mockPackageRepo),
      );
      controller.onInit();
    });

    test('POS role capabilities distinguish edit, cancel and delete', () {
      PermissionService.instance.setWorkspaceContext(
        scope: RoleScope.pos,
        tenantId: 10,
        roleKey: 'POS_USER',
        permissions: [
          AppPermissions.requestsCreate,
          AppPermissions.requestsCancel,
        ],
      );

      expect(ordersController.canCreateOrder, isTrue);
      expect(ordersController.canEditOrder, isFalse);
      expect(ordersController.canCancelOrder, isTrue);
      expect(ordersController.canDeleteOrder, isFalse);
    });

    test(
      'POS roles without requests.report use loaded request counts without calling the summary endpoint',
      () async {
        await ordersController.loadInitialData();

        expect(ordersController.canViewRequestSummary, isFalse);
        expect(mockRequestRepo.requestSummaryCalls, 0);
        expect(ordersController.statusSummary.value, isNull);
        expect(ordersController.totalOrdersCount, 2);
        expect(ordersController.pendingOrdersCount, 1);
        expect(ordersController.approvedOrdersCount, 1);
      },
    );

    test(
      'duplicate POS request mutations are ignored while one is active',
      () async {
        ordersController.isProcessingMutation.value = true;

        await ordersController.cancelRequest(1);
        await ordersController.deleteRequest(1);

        expect(mockRequestRepo.cancelCalls, 0);
        expect(mockRequestRepo.deleteCalls, 0);
        expect(mockRequestRepo.items.first.isPending, isTrue);
      },
    );

    test('Initializes state and loads requests with cursor', () async {
      await ordersController.loadInitialData();
      expect(ordersController.requests.length, 2);
      expect(ordersController.nextCursor.value, 'cursor_page_2');
      expect(ordersController.hasMore, true);
      expect(ordersController.selectedPosId.value, 20);
    });

    test('setStatusFilter reloads requests filtered by status', () async {
      ordersController.setStatusFilter('PENDING');
      await ordersController.loadRequests();

      expect(ordersController.requests.length, 1);
      expect(ordersController.requests.first.requestId, 1);
    });

    test(
      'cancelRequest updates request status to CANCELLED in-place',
      () async {
        await ordersController.cancelRequest(1);
        expect(ordersController.requests.first.isCancelled, true);
      },
    );

    test(
      'loads the catalogue without silently selecting or adding a package',
      () async {
        await controller.loadLinkedNetworks(20);
        expect(controller.linkedNetworks.length, 1);
        expect(controller.selectedNetworkId.value, 10);

        await controller.loadNetworkPackages(10);
        expect(controller.availablePackages.length, 1);
        expect(controller.selectedPackage.value, isNull);
        expect(controller.requestedVoucherCount, 0);
        expect(controller.procurementCart, isEmpty);
      },
    );

    test('procurement POS picker uses authorized directory search and cursor pagination', () async {
      mockCommercialRepo.nextPosCursor = 'pos-cursor-2';

      await controller.loadMyPos();
      expect(controller.hasMoreMyPos.value, isTrue);
      expect(mockCommercialRepo.posPageRequests.last.perPage, 20);

      controller.onPosSearchChanged('الأمانة');
      await Future<void>.delayed(const Duration(milliseconds: 500));

      expect(mockCommercialRepo.posPageRequests.last.search, 'الأمانة');
      expect(controller.selectedPosId.value, 20);
      expect(controller.hasMoreMyPos.value, isTrue);

      await controller.loadMoreMyPos();

      expect(mockCommercialRepo.posPageRequests.last.cursor, 'pos-cursor-2');
      expect(controller.selectedPosId.value, 20);
    });

    test('supplier network picker uses debounced server search and cursor pagination', () async {
      mockCommercialRepo.nextNetworkCursor = 'network-cursor-2';

      await controller.loadLinkedNetworks(20);
      expect(controller.hasMoreLinkedNetworks.value, isTrue);
      expect(mockCommercialRepo.networkListRequests.last.cursor, isNull);

      controller.onNetworkSearchChanged('شبكة صنعاء');
      await Future<void>.delayed(const Duration(milliseconds: 500));

      expect(mockCommercialRepo.networkListRequests.last.search, 'شبكة صنعاء');
      expect(controller.selectedNetworkId.value, 10);
      expect(controller.hasMoreLinkedNetworks.value, isTrue);

      await controller.loadMoreLinkedNetworks();

      expect(
        mockCommercialRepo.networkListRequests.last.cursor,
        'network-cursor-2',
      );
      expect(mockCommercialRepo.networkListRequests.last.perPage, 20);
      expect(controller.selectedNetworkId.value, 10);
    });

    test(
      'does not issue package searches when the initial catalogue is empty',
      () async {
        mockPackageRepo.packages.clear();
        await controller.loadLinkedNetworks(20);
        final initialCalls = mockPackageRepo.getPackagesCalls;

        controller.onPackageSearchChanged('محاولة بحث');
        await Future<void>.delayed(const Duration(milliseconds: 500));

        expect(mockPackageRepo.getPackagesCalls, initialCalls);
        expect(mockPackageRepo.lastSearch, isNull);
        expect(controller.availablePackages, isEmpty);
      },
    );

    test(
      'package search never clears quantities already stored in the cart',
      () async {
        await controller.loadLinkedNetworks(20);
        controller.adjustPackageQuantity(samplePackage, 175);

        controller.onPackageSearchChanged('غير موجودة');
        // Search is intentionally debounced and independent from cart pricing refresh.
        await Future<void>.delayed(const Duration(milliseconds: 500));

        expect(mockPackageRepo.lastSearch, 'غير موجودة');
        expect(controller.availablePackages, isEmpty);
        expect(controller.cartQuantityForPackage(5), 175);
        expect(controller.procurementCart.single.package.packageId, 5);
      },
    );

    test(
      'catalogue quantity controls maintain independent package quantities',
      () async {
        await controller.loadLinkedNetworks(20);
        const secondPackage = PackageEntity(
          packageId: 6,
          networkId: 10,
          packageName: 'باقة الفضة',
          packageBalance: 5000,
          packageVoucherCount: 60,
          packageVoucherPrice: 900.0,
          packageDefaultCashDiscount: 0,
          packageDefaultCreditDiscount: 0,
          cashDiscountAmount: 0,
          creditDiscountAmount: 0,
          effectiveCashPrice: 900,
          effectiveCreditPrice: 900,
          status: true,
        );

        controller.adjustPackageQuantity(samplePackage, 1);
        controller.adjustPackageQuantity(secondPackage, 1);
        controller.adjustPackageQuantity(samplePackage, 1);

        expect(controller.cartQuantityForPackage(5), 2);
        expect(controller.cartQuantityForPackage(6), 1);
        expect(controller.procurementCart.length, 2);

        controller.adjustPackageQuantity(samplePackage, -2);
        expect(controller.cartQuantityForPackage(5), 0);
        expect(controller.cartQuantityForPackage(6), 1);
        expect(controller.procurementCart.length, 1);
      },
    );

    test(
      'manual quantities accept non-sheet multiples and zero removes the line',
      () async {
        await controller.loadLinkedNetworks(20);
        controller.setPackageVoucherCount(samplePackage, 175);
        expect(controller.cartQuantityForPackage(5), 175);
        expect(controller.procurementCart.single.voucherCount, 175);
        expect(controller.procurementCart.single.sheets, 1.75);

        controller.setPackageVoucherCount(samplePackage, 0);
        expect(controller.procurementCart, isEmpty);
      },
    );

    testWidgets(
      'POS request invoice link opens the purchase invoice route',
      (tester) async {
        Get.testMode = true;
        addTearDown(() => Get.testMode = false);
        await tester.pumpWidget(
          GetMaterialApp(
            getPages: [
              GetPage<void>(
                name: AppRoutes.purchaseInvoiceDetails,
                page: () => Scaffold(
                  body: Text('invoice:${Get.arguments}'),
                ),
              ),
            ],
            home: const SizedBox.shrink(),
          ),
        );

        final navigation = ordersController.openInvoice(501);
        await tester.pumpAndSettle();

        expect(Get.currentRoute, AppRoutes.purchaseInvoiceDetails);
        expect(find.text('invoice:501'), findsOneWidget);

        Get.back<void>();
        await tester.pumpAndSettle();
        await navigation;
      },
    );
  });

  group('NetworkProcurementReviewController Tests (M6.2)', () {
    late MockRequestRepository mockRequestRepo;
    late MockCommercialRepository mockCommercialRepo;
    late NetworkProcurementReviewController controller;

    setUp(() {
      PermissionService.instance.setWorkspaceContext(
        scope: RoleScope.network,
        tenantId: 1,
        roleKey: 'NETWORK_OWNER',
        permissions: [
          AppPermissions.requestsView,
          AppPermissions.requestsApprove,
          AppPermissions.requestsReject,
          AppPermissions.requestsPreviewModification,
        ],
      );
      mockRequestRepo = MockRequestRepository([sampleRequest1, sampleRequest2]);
      mockCommercialRepo = MockCommercialRepository(networks: [sampleNetwork]);

      controller = NetworkProcurementReviewController(
        getRequestsUseCase: GetRequestsUseCase(mockRequestRepo),
        approveRequestUseCase: ApproveRequestUseCase(mockRequestRepo),
        rejectRequestUseCase: RejectRequestUseCase(mockRequestRepo),
        previewRequestModificationUseCase: PreviewRequestModificationUseCase(
          mockRequestRepo,
        ),
        getPackagesUseCase: GetPackagesUseCase(
          MockPackageCatalogRepository([samplePackage]),
        ),
        getRequestDetailsUseCase: GetRequestDetailsUseCase(mockRequestRepo),
        getMyNetworksUseCase: GetMyNetworksUseCase(mockCommercialRepo),
      );
      controller.onInit();
    });

    test('Request modification requires preview-modification grant, not requests.edit', () {
      expect(controller.canModifyRequests, isTrue);
      PermissionService.instance.setWorkspaceContext(
        scope: RoleScope.network,
        tenantId: 1,
        roleKey: 'NETWORK_OWNER',
        permissions: [AppPermissions.requestsEdit],
      );
      expect(controller.canModifyRequests, isFalse);
      PermissionService.instance.setWorkspaceContext(
        scope: RoleScope.network,
        tenantId: 1,
        roleKey: 'NETWORK_OWNER',
        permissions: [AppPermissions.requestsPreviewModification],
      );
      expect(controller.canModifyRequests, isTrue);
    });

    test(
      'Initializes incoming review queue and auto-selects network',
      () async {
        await controller.loadNetworksAndRequests();
        expect(controller.requests.length, 2);
        expect(controller.selectedNetworkId.value, 10);
        expect(controller.nextCursor.value, 'cursor_page_2');
      },
    );

    test(
      'network filter reloads after CustomDropdown pre-updates its listenable',
      () async {
        controller.selectedNetworkId.value = 30;
        await controller.onNetworkFilterChanged(30);

        expect(mockRequestRepo.lastRequestedNetworkId, 30);
        expect(controller.requests, isEmpty);
      },
    );

    test('approveRequest approves pending request and updates list', () async {
      await controller.approveRequest(1, requestNote: 'تم الفحص');
      expect(controller.requests.first.isApproved, true);
    });

    test(
      'duplicate procurement decisions are ignored while one is active',
      () async {
        controller.isProcessingDecision.value = true;

        await controller.approveRequest(1);
        await controller.rejectRequest(1, 'سبب رفض صالح');

        expect(mockRequestRepo.approvalCalls, 0);
        expect(mockRequestRepo.rejectionCalls, 0);
        expect(mockRequestRepo.items.first.isPending, isTrue);
      },
    );

    test('stale modification preview is never approved', () async {
      controller.editingRequestId.value = 1;
      controller.modificationLines
        ..clear()
        ..add(
          const RequestModificationLineEntity(packageId: 5, voucherCount: 20),
        );
      controller.currentPreview.value = const RequestModificationPreviewEntity(
        requestId: 1,
        originalTotalAmount: 30000,
        previewTotalAmount: 27000,
        grossTotalAmount: 30000,
        totalDiscountAmount: 3000,
        saleType: 'CASH',
        saleTypeLabel: 'نقدي',
        hasModifications: true,
        items: [
          RequestModificationPreviewItemEntity(
            packageId: 6,
            packageName: 'باقة مختلفة',
            voucherCount: 20,
            voucherPrice: 1000,
            itemDiscount: 10,
            itemTotalAmount: 18000,
            grossTotalAmount: 20000,
            discountAmount: 2000,
            source: 'ORIGINAL',
            changeType: 'QUANTITY_MODIFIED',
          ),
        ],
        removedItems: [],
      );

      await controller.approvePreview();

      expect(mockRequestRepo.approvalCalls, 0);
      expect(mockRequestRepo.items.first.isPending, isTrue);
      expect(controller.currentPreview.value, isNull);
    });

    test('rejectRequest rejects request with mandatory reason', () async {
      await controller.rejectRequest(1, 'الكمية المطلوبة غير متوفرة حالياً');
      expect(controller.requests.first.isRejected, true);
      expect(
        controller.requests.first.requestNote,
        'الكمية المطلوبة غير متوفرة حالياً',
      );
    });

    test('rejectRequest with empty reason prevents mutation', () async {
      await controller.rejectRequest(1, '');
      expect(controller.requests.first.isPending, true);
    });

    testWidgets(
      'Network request invoice link opens the sale invoice route',
      (tester) async {
        Get.testMode = true;
        addTearDown(() => Get.testMode = false);
        await tester.pumpWidget(
          GetMaterialApp(
            getPages: [
              GetPage<void>(
                name: AppRoutes.saleInvoiceDetails,
                page: () => Scaffold(
                  body: Text('invoice:${Get.arguments}'),
                ),
              ),
            ],
            home: const SizedBox.shrink(),
          ),
        );

        final navigation = controller.openInvoice(502);
        await tester.pumpAndSettle();

        expect(Get.currentRoute, AppRoutes.saleInvoiceDetails);
        expect(find.text('invoice:502'), findsOneWidget);

        Get.back<void>();
        await tester.pumpAndSettle();
        await navigation;
      },
    );
  });
}
