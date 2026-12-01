import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/core/models/user_model.dart';
import 'package:netsales/core/services/session_service.dart';
import 'package:netsales/core/services/storage_service.dart';
import 'package:netsales/features/catalog/domain/entities/package_entity.dart';
import 'package:netsales/features/catalog/domain/repositories/package_catalog_repository.dart';
import 'package:netsales/features/catalog/domain/usecases/get_packages_use_case.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/features/commercial/domain/repositories/commercial_repository.dart';
import 'package:netsales/features/commercial/domain/usecases/get_network_pos_list_use_case.dart';
import 'package:netsales/features/invoices/domain/repositories/invoice_repository.dart';
import 'package:netsales/features/invoices/domain/usecases/create_direct_sale_invoice_use_case.dart';
import 'package:netsales/features/invoices/presentation/controllers/network_direct_invoice_controller.dart';

class _PackageRepository implements PackageCatalogRepository {
  final requestedPosIds = <int?>[];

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
    requestedPosIds.add(posId);
    return const PaginatedList<PackageEntity>(items: []);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CommercialRepository implements CommercialRepository {
  _CommercialRepository(this.links);

  final List<NetworkPosLinkEntity> links;

  @override
  Future<PaginatedList<NetworkPosLinkEntity>> getNetworkPosList({
    required int networkId,
    bool? status,
    String? search,
    String? cursor,
    int? perPage,
  }) async {
    return PaginatedList<NetworkPosLinkEntity>(items: links);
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
  late NetworkDirectInvoiceController controller;

  Future<void> prepareWorkspace() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.instance.init();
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
    packages = _PackageRepository();
  });

  tearDown(() {
    controller.onClose();
    SessionService.instance.user.value = null;
    Get.reset();
  });

  NetworkDirectInvoiceController createController(
    List<NetworkPosLinkEntity> links,
  ) {
    controller = NetworkDirectInvoiceController(
      createDirectSaleInvoiceUseCase: CreateDirectSaleInvoiceUseCase(
        _InvoiceRepository(),
      ),
      getPackagesUseCase: GetPackagesUseCase(packages),
      getNetworkPosListUseCase: GetNetworkPosListUseCase(
        _CommercialRepository(links),
      ),
    );
    return controller;
  }

  test('clears a stale POS and loads network-default package pricing when no POS remains linked', () async {
    createController(const []);
    controller.selectedPosId.value = 99;

    await controller.loadInitialData();

    expect(controller.posLinks, isEmpty);
    expect(controller.selectedPosId.value, isNull);
    expect(controller.effectivePosId, isNull);
    expect(packages.requestedPosIds, [null]);
    expect(controller.canSubmitInvoice, isFalse);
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
    expect(packages.requestedPosIds, [null]);
  });
}
