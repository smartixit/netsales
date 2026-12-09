import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/enums/sale_type.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/features/invoices/domain/entities/direct_sale_invoice_item_input_entity.dart';
import 'package:netsales/features/invoices/domain/entities/invoice_entity.dart';
import 'package:netsales/features/invoices/domain/repositories/invoice_document_repository.dart';
import 'package:netsales/features/invoices/domain/repositories/invoice_repository.dart';
import 'package:netsales/features/invoices/domain/usecases/get_invoice_details_use_case.dart';
import 'package:netsales/features/invoices/domain/usecases/get_network_invoices_use_case.dart';
import 'package:netsales/features/invoices/domain/usecases/get_pos_invoices_use_case.dart';
import 'package:netsales/features/invoices/domain/usecases/invoice_document_use_case.dart';
import 'package:netsales/features/invoices/presentation/controllers/invoice_details_controller.dart';
import 'package:netsales/features/invoices/presentation/controllers/network_invoices_controller.dart';
import 'package:netsales/features/invoices/presentation/controllers/pos_invoices_controller.dart';

class MockInvoiceDocumentRepository implements InvoiceDocumentRepository {
  @override
  Future<bool> exportAndSaveInvoice(InvoiceEntity invoice) async => true;

  @override
  Future<bool> shareInvoice(InvoiceEntity invoice) async => true;

  @override
  Future<bool> printInvoice(InvoiceEntity invoice) async => true;
}

class MockInvoiceRepository implements InvoiceRepository {
  List<InvoiceEntity> mockList = [];
  String? returnNextCursor;
  InvoiceEntity? mockDetails;
  int callCount = 0;
  String? lastSearch;
  String? lastSaleType;

  @override
  Future<PaginatedList<InvoiceEntity>> getInvoices({
    int? networkId,
    int? posId,
    String? saleType,
    String? paymentStatus,
    String? search,
    String? fromDate,
    String? toDate,
    String? cursor,
    int? perPage,
  }) async {
    callCount++;
    lastSearch = search;
    lastSaleType = saleType;

    return PaginatedList<InvoiceEntity>(
      items: mockList,
      nextCursor: returnNextCursor,
      prevCursor: null,
    );
  }

  @override
  Future<InvoiceEntity> createDirectInvoice({
    required int networkId,
    required int posId,
    required SaleType saleType,
    required List<DirectSaleInvoiceItemInputEntity> items,
    required String idempotencyKey,
    double? paidAmount,
  }) async {
    if (networkId <= 0 ||
        posId <= 0 ||
        items.isEmpty ||
        idempotencyKey.trim().isEmpty) {
      throw ArgumentError('Invalid direct invoice test payload.');
    }
    return mockDetails ??
        InvoiceEntity(
          invoiceId: 999,
          networkId: networkId,
          posId: posId,
          saleTypeRaw: saleType.wireValue,
          invoiceTotalAmount: 0,
        );
  }

  @override
  Future<InvoiceEntity> getInvoiceDetails(int invoiceId) async {
    return mockDetails ??
        InvoiceEntity(
          invoiceId: invoiceId,
          networkId: 1,
          posId: 2,
          invoiceTotalAmount: 2500.0,
          paidAmount: 2500.0,
          remainingAmount: 0.0,
          paymentStatusRaw: 'PAID',
        );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockInvoiceRepository mockRepo;
  late GetNetworkInvoicesUseCase getNetworkInvoicesUseCase;
  late GetPosInvoicesUseCase getPosInvoicesUseCase;
  late GetInvoiceDetailsUseCase getInvoiceDetailsUseCase;
  late InvoiceDocumentUseCase invoiceDocumentUseCase;

  const sampleInvoice1 = InvoiceEntity(
    invoiceId: 1,
    networkId: 1,
    posId: 2,
    invoiceTotalAmount: 1500.0,
    paidAmount: 1500.0,
    remainingAmount: 0.0,
    paymentStatusRaw: 'PAID',
  );

  const sampleInvoice2 = InvoiceEntity(
    invoiceId: 2,
    networkId: 1,
    posId: 3,
    invoiceTotalAmount: 3000.0,
    paidAmount: 1000.0,
    remainingAmount: 2000.0,
    paymentStatusRaw: 'PARTIALLY_PAID',
  );

  setUp(() {
    mockRepo = MockInvoiceRepository();
    getNetworkInvoicesUseCase = GetNetworkInvoicesUseCase(mockRepo);
    getPosInvoicesUseCase = GetPosInvoicesUseCase(mockRepo);
    getInvoiceDetailsUseCase = GetInvoiceDetailsUseCase(mockRepo);
    invoiceDocumentUseCase = InvoiceDocumentUseCase(
      MockInvoiceDocumentRepository(),
    );
  });

  group('NetworkInvoicesController Tests', () {
    test('Initial loading populates invoices list correctly', () async {
      mockRepo.mockList = [sampleInvoice1, sampleInvoice2];

      final controller = NetworkInvoicesController(
        getNetworkInvoicesUseCase: getNetworkInvoicesUseCase,
      );

      await controller.loadInvoices(isRefresh: true);

      expect(controller.invoices.length, equals(2));
      expect(controller.invoices.first.invoiceId, equals(1));
      expect(controller.invoices[1].invoiceId, equals(2));
      expect(controller.isLoading.value, isFalse);
    });

    test(
      'Cursor pagination appends invoices and handles deduplication',
      () async {
        mockRepo.mockList = [sampleInvoice1];
        mockRepo.returnNextCursor = 'cursor-token-123';

        final controller = NetworkInvoicesController(
          getNetworkInvoicesUseCase: getNetworkInvoicesUseCase,
        );

        await controller.loadInvoices(isRefresh: true);
        expect(controller.invoices.length, equals(1));
        expect(controller.hasMore, isTrue);

        mockRepo.mockList = [sampleInvoice1, sampleInvoice2];
        mockRepo.returnNextCursor = null;

        await controller.loadMoreInvoices();

        expect(controller.invoices.length, equals(2));
        expect(controller.hasMore, isFalse);
      },
    );

    test('Changing sale type filter resets list and queries backend', () async {
      mockRepo.mockList = [sampleInvoice1];

      final controller = NetworkInvoicesController(
        getNetworkInvoicesUseCase: getNetworkInvoicesUseCase,
      );

      await controller.loadInvoices(isRefresh: true);
      expect(controller.invoices.length, equals(1));

      controller.onSaleTypeChanged('CREDIT');

      expect(controller.selectedSaleType.value, equals('CREDIT'));
      expect(mockRepo.lastSaleType, equals('CREDIT'));
    });

    test(
      'toggleInvoiceExpansion manages exclusive accordion expansion correctly',
      () {
        final controller = NetworkInvoicesController(
          getNetworkInvoicesUseCase: getNetworkInvoicesUseCase,
        );

        expect(controller.expandedInvoiceId.value, isNull);

        controller.toggleInvoiceExpansion(1);
        expect(controller.expandedInvoiceId.value, equals(1));

        controller.toggleInvoiceExpansion(2);
        expect(controller.expandedInvoiceId.value, equals(2));

        controller.toggleInvoiceExpansion(2);
        expect(controller.expandedInvoiceId.value, isNull);
      },
    );
  });

  group('PosInvoicesController Tests', () {
    test('Initial loading populates POS purchase invoices', () async {
      mockRepo.mockList = [sampleInvoice1];

      final controller = PosInvoicesController(
        getPosInvoicesUseCase: getPosInvoicesUseCase,
      );

      await controller.loadInvoices(isRefresh: true);

      expect(controller.invoices.length, equals(1));
      expect(controller.invoices.first.invoiceId, equals(1));
      expect(controller.isLoading.value, isFalse);
    });

    test('Reset filters clears search and restores full list', () async {
      final controller = PosInvoicesController(
        getPosInvoicesUseCase: getPosInvoicesUseCase,
      );

      controller.searchController.text = 'فاتورة 99';
      controller.selectedSaleType.value = 'CASH';

      controller.resetFilters();

      expect(controller.searchController.text, isEmpty);
      expect(controller.searchQuery.value, isEmpty);
      expect(controller.selectedSaleType.value, isNull);
    });

    test('PosInvoicesController toggleInvoiceExpansion works correctly', () {
      final controller = PosInvoicesController(
        getPosInvoicesUseCase: getPosInvoicesUseCase,
      );

      controller.toggleInvoiceExpansion(10);
      expect(controller.expandedInvoiceId.value, equals(10));
      controller.toggleInvoiceExpansion(10);
      expect(controller.expandedInvoiceId.value, isNull);
    });
  });

  group('InvoiceDetailsController Tests', () {
    test('loadInvoiceDetails sets invoice entity correctly', () async {
      mockRepo.mockDetails = sampleInvoice2;

      final controller = InvoiceDetailsController(
        getInvoiceDetailsUseCase: getInvoiceDetailsUseCase,
        invoiceDocumentUseCase: invoiceDocumentUseCase,
      );

      await controller.loadInvoiceDetails(2);

      expect(controller.invoice.value, isNotNull);
      expect(controller.invoice.value!.invoiceId, equals(2));
      expect(controller.invoice.value!.remainingAmount, equals(2000.0));
      expect(controller.isLoading.value, isFalse);
    });

    testWidgets(
      'Linked request navigation works from network, POS, and invoice details',
      (tester) async {
        Get.testMode = true;
        addTearDown(() => Get.testMode = false);
        int? openedRequestId;

        await tester.pumpWidget(
          GetMaterialApp(
            getPages: [
              GetPage<void>(
                name: AppRoutes.voucherRequestDetails,
                page: () => Builder(
                  builder: (_) {
                    openedRequestId = Get.arguments as int?;
                    return Scaffold(body: Text('request:$openedRequestId'));
                  },
                ),
              ),
            ],
            home: const SizedBox.shrink(),
          ),
        );

        const linkedInvoice = InvoiceEntity(
          invoiceId: 90,
          networkId: 1,
          posId: 2,
          requestId: 77,
          invoiceTotalAmount: 1500,
        );
        final networkController = NetworkInvoicesController(
          getNetworkInvoicesUseCase: getNetworkInvoicesUseCase,
        );
        final posController = PosInvoicesController(
          getPosInvoicesUseCase: getPosInvoicesUseCase,
        );
        final detailsController = InvoiceDetailsController(
          getInvoiceDetailsUseCase: getInvoiceDetailsUseCase,
          invoiceDocumentUseCase: invoiceDocumentUseCase,
        )..invoice.value = linkedInvoice;

        networkController.openLinkedRequest(linkedInvoice);
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.voucherRequestDetails);
        expect(openedRequestId, 77);
        expect(find.text('request:77'), findsOneWidget);

        Get.back<void>();
        await tester.pumpAndSettle();
        openedRequestId = null;

        posController.openLinkedRequest(linkedInvoice);
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.voucherRequestDetails);
        expect(openedRequestId, 77);
        expect(find.text('request:77'), findsOneWidget);

        Get.back<void>();
        await tester.pumpAndSettle();
        openedRequestId = null;

        detailsController.openLinkedRequest();
        await tester.pumpAndSettle();
        expect(Get.currentRoute, AppRoutes.voucherRequestDetails);
        expect(openedRequestId, 77);
        expect(find.text('request:77'), findsOneWidget);

        Get.back<void>();
        await tester.pumpAndSettle();
        networkController.onClose();
        posController.onClose();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Linked request navigation ignores invoices without a request id',
      (tester) async {
        Get.testMode = true;
        addTearDown(() => Get.testMode = false);
        await tester.pumpWidget(
          GetMaterialApp(
            getPages: [
              GetPage<void>(
                name: AppRoutes.voucherRequestDetails,
                page: () => const Scaffold(body: Text('request details')),
              ),
            ],
            home: const Scaffold(body: Text('invoice details')),
          ),
        );

        final controller =
            InvoiceDetailsController(
                getInvoiceDetailsUseCase: getInvoiceDetailsUseCase,
                invoiceDocumentUseCase: invoiceDocumentUseCase,
              )
              ..invoice.value = const InvoiceEntity(
                invoiceId: 91,
                networkId: 1,
                posId: 2,
                invoiceTotalAmount: 1000,
              );

        controller.openLinkedRequest();
        await tester.pumpAndSettle();

        expect(Get.currentRoute, isNot(AppRoutes.voucherRequestDetails));
        expect(find.text('request details'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
