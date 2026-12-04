import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/core/models/user_model.dart';
import 'package:netsales/core/services/session_service.dart';
import 'package:netsales/core/services/storage_service.dart';
import 'package:netsales/core/services/workspace_service.dart';
import 'package:netsales/core/enums/sale_type.dart';
import 'package:netsales/features/catalog/domain/entities/effective_package_discount_entity.dart';
import 'package:netsales/features/catalog/domain/entities/package_entity.dart';
import 'package:netsales/features/catalog/domain/repositories/package_catalog_repository.dart';
import 'package:netsales/features/catalog/domain/usecases/get_effective_package_discounts_for_pos_use_case.dart';
import 'package:netsales/features/catalog/domain/usecases/get_packages_use_case.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/features/commercial/domain/repositories/commercial_repository.dart';
import 'package:netsales/features/commercial/domain/usecases/get_network_pos_list_use_case.dart';
import 'package:netsales/features/invoices/domain/repositories/invoice_repository.dart';
import 'package:netsales/features/invoices/domain/usecases/create_direct_sale_invoice_use_case.dart';
import 'package:netsales/features/invoices/presentation/controllers/network_direct_invoice_controller.dart';

class _PackageRepository implements PackageCatalogRepository {
  final requestedPosIds = <int?>[];
  final effectiveDiscounts = <EffectivePackageDiscountEntity>[];
  final effectivePosIds = <int>[];
  int effectiveDiscountCalls = 0;
  int getPackagesCalls = 0;
  final searches = <String?>[];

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
    requestedPosIds.add(posId);
    searches.add(search);
    return const PaginatedList<PackageEntity>(items: []);
  }

  @override
  Future<List<EffectivePackageDiscountEntity>> getEffectiveDiscountsForPos({
    required int networkId,
    required int posId,
  }) async {
    effectiveDiscountCalls++;
    expect(networkId, 10);
    effectivePosIds.add(posId);
    return effectiveDiscounts;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CommercialRepository implements CommercialRepository {
  _CommercialRepository(this.links, {this.shouldFail = false});

  final List<NetworkPosLinkEntity> links;
  final bool shouldFail;
  final requests = <({String? search, String? cursor, int? perPage})>[];
  String? nextCursor;

  @override
  Future<PaginatedList<NetworkPosLinkEntity>> getNetworkPosList({
    required int networkId,
    bool? status,
    String? search,
    String? cursor,
    int? perPage,
  }) async {
    requests.add((search: search, cursor: cursor, perPage: perPage));
    if (shouldFail) throw StateError('POS list unavailable');
    return PaginatedList<NetworkPosLinkEntity>(
      items: links,
      nextCursor: cursor == null ? nextCursor : null,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _InvoiceRepository implements InvoiceRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

NetworkPosLinkEntity _link(int posId, {required bool active}) =>
    NetworkPosLinkEntity(
      networkPosId: posId + 100,
      networkId: 10,
      posId: posId,
      status: active,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _PackageRepository packages;
  late _CommercialRepository commercial;
  late NetworkDirectInvoiceController controller;

  Future<void> prepareWorkspace() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.instance.init();
    Get.put<WorkspaceService>(WorkspaceService.instance);
    SessionService.instance.user.value = const UserModel(
      userId: 7,
      userFullName: 'Network Owner',
      userPhoneNumber: '770000000',
    );
    await StorageService.instance.setInt('active_network_tenant_7', 10);
  }

  setUp(() async {
    Get.reset();
    await prepareWorkspace();
    Get.put<WorkspaceService>(WorkspaceService.instance);
    packages = _PackageRepository();
  });

  tearDown(() {
    controller.onClose();
    SessionService.instance.user.value = null;
    Get.reset();
  });

  NetworkDirectInvoiceController createController(
    List<NetworkPosLinkEntity> links, {
    bool posListShouldFail = false,
  }) {
    commercial = _CommercialRepository(links, shouldFail: posListShouldFail);
    controller = NetworkDirectInvoiceController(
      createDirectSaleInvoiceUseCase: CreateDirectSaleInvoiceUseCase(
        _InvoiceRepository(),
      ),
      getPackagesUseCase: GetPackagesUseCase(packages),
      getEffectivePackageDiscountsForPosUseCase:
          GetEffectivePackageDiscountsForPosUseCase(packages),
      getNetworkPosListUseCase: GetNetworkPosListUseCase(commercial),
    );
    return controller;
  }

  test('does not load or expose packages when no POS is linked', () async {
    createController(const []);
    controller.selectedPosId.value = 99;

    await controller.loadInitialData();

    expect(controller.posLinks, isEmpty);
    expect(controller.selectedPosId.value, isNull);
    expect(controller.effectivePosId, isNull);
    expect(packages.requestedPosIds, isEmpty);
    expect(packages.effectiveDiscountCalls, 0);
    expect(controller.availablePackages, isEmpty);
    expect(controller.directInvoiceCart, isEmpty);
    expect(controller.canSubmitInvoice, isFalse);

    await controller.loadPackages();
    await controller.loadMorePackages();

    expect(packages.requestedPosIds, isEmpty);
  });

  test('does not issue package searches when the initial catalogue is empty', () async {
    createController([_link(20, active: true)]);

    await controller.loadInitialData();
    final initialCalls = packages.getPackagesCalls;

    controller.onPackageSearchChanged('محاولة بحث');
    await Future<void>.delayed(const Duration(milliseconds: 500));

    expect(packages.getPackagesCalls, initialCalls);
    expect(packages.searches, [null]);
    expect(controller.availablePackages, isEmpty);
  });

  test('invoice POS picker uses debounced server search and cursor pagination', () async {
    createController([_link(20, active: true), _link(30, active: true)]);
    commercial.nextCursor = 'pos-cursor-2';
    controller.onInit();
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(controller.hasMorePosLinks.value, isTrue);

    controller.onPosSearchChanged('الأمانة');
    await Future<void>.delayed(const Duration(milliseconds: 500));

    expect(commercial.requests.last.search, 'الأمانة');
    expect(controller.selectedPosId.value, 20);
    expect(controller.hasMorePosLinks.value, isTrue);

    await controller.loadMorePosLinks();

    expect(commercial.requests.last.cursor, 'pos-cursor-2');
    expect(commercial.requests.last.perPage, 20);
    expect(controller.selectedPosId.value, 20);
  });

  test('does not load packages when fetching linked POS list fails', () async {
    createController(const [], posListShouldFail: true);

    await controller.loadInitialData();

    expect(controller.posLinks, isEmpty);
    expect(controller.effectivePosId, isNull);
    expect(controller.posErrorMessage.value, isNotNull);
    expect(packages.requestedPosIds, isEmpty);
    expect(packages.effectiveDiscountCalls, 0);
    expect(controller.availablePackages, isEmpty);
  });

  test('replaces a stale POS selection with a currently active linked POS', () async {
    createController([
      _link(20, active: false),
      _link(30, active: true),
    ]);
    controller.selectedPosId.value = 99;

    await controller.loadInitialData();

    expect(controller.posLinks.map((link) => link.posId), [30]);
    expect(controller.selectedPosId.value, 30);
    expect(controller.effectivePosId, 30);
    expect(packages.requestedPosIds, [30]);
  });

  test('never scopes package pricing to an inactive POS relationship', () async {
    createController([_link(20, active: false)]);
    controller.selectedPosId.value = 20;

    await controller.loadInitialData();

    expect(controller.selectedPosId.value, isNull);
    expect(packages.requestedPosIds, isEmpty);
  });

  test(
    'uses active POS-specific rates and server savings for invoice preview',
    () async {
      const discount = EffectivePackageDiscountEntity(
        packageId: 101,
        isEffectiveNow: true,
        discountCash: 15,
        discountCredit: 8,
        isCustom: true,
        originalPackagePrice: 1200,
        effectiveCashPrice: 1020,
        effectiveCreditPrice: 1104,
        cashSavings: 180,
        creditSavings: 96,
      );
      packages.effectiveDiscounts.add(discount);
      createController([_link(20, active: true)]);

      await controller.loadInitialData();

      expect(packages.effectiveDiscountCalls, 1);
      expect(packages.effectivePosIds, [20]);
      expect(controller.discountForPackage(101)?.discountCash, 15);
      expect(controller.discountForPackage(101)?.effectiveCashPrice, 1020);

      const package = PackageEntity(
        packageId: 101,
        networkId: 10,
        packageName: 'باقة الاختبار',
        packageBalance: 1024,
        packageVoucherCount: 100,
        packageVoucherPrice: 1200,
        packageDefaultCashDiscount: 5,
        packageDefaultCreditDiscount: 2,
        cashDiscountAmount: 60,
        creditDiscountAmount: 24,
        effectiveCashPrice: 1140,
        effectiveCreditPrice: 1176,
        status: true,
      );
      controller.setPackageVoucherCount(package, 2);

      expect(controller.directInvoiceCart.single.effectiveDiscount, same(discount));
      expect(controller.checkoutGrossAmount, 2400);
      expect(controller.checkoutDiscountAmount, 360);
      expect(controller.checkoutNetAmount, 2040);

      controller.selectedSaleType.value = SaleType.credit;
      expect(controller.checkoutDiscountAmount, 192);
      expect(controller.checkoutNetAmount, 2208);
    },
  );

}
