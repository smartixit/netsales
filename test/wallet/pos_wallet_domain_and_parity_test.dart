import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/enums/accounting_status.dart';
import 'package:netsales/core/enums/role_scope.dart';
import 'package:netsales/core/enums/wallet_operation_type.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/commercial/presentation/bindings/commercial_binding.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';
import 'package:netsales/features/reports/presentation/bindings/operational_reports_binding.dart';
import 'package:netsales/features/reports/presentation/controllers/operational_reports_controller.dart';
import 'package:netsales/features/wallet/data/models/pos_wallet_log_model.dart';
import 'package:netsales/features/wallet/data/models/pos_wallet_model.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_entity.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_log_entity.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_operation_result_entity.dart';
import 'package:netsales/features/wallet/domain/repositories/pos_wallet_repository.dart';
import 'package:netsales/features/wallet/domain/usecases/deposit_pos_wallet_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/get_pos_wallet_by_network_and_pos_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/get_pos_wallet_logs_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/transfer_network_to_pos_wallet_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/update_pos_credit_limit_use_case.dart';
import 'package:netsales/features/wallet/domain/usecases/withdraw_pos_wallet_use_case.dart';
import 'package:netsales/features/wallet/presentation/controllers/pos_wallet_statement_controller.dart';
import 'package:netsales/features/wallet/presentation/widgets/pos_wallet_record_sheet.dart';
import 'package:netsales/widgets/indicators/custom_segmented_bar.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

class MockPosWalletRepository implements PosWalletRepository {
  PosWalletEntity? stubbedWallet;
  PaginatedList<PosWalletLogEntity>? stubbedLogs;
  WalletOperationType? capturedOperationType;
  final List<String?> requestedSearches = [];
  final List<String?> requestedCursors = [];
  final List<Completer<PaginatedList<PosWalletLogEntity>>> pendingLogRequests =
      [];
  final List<PaginatedList<PosWalletLogEntity>> queuedLogPages = [];
  bool deferLogRequests = false;
  Object? logRequestError;
  Completer<PosWalletOperationResultEntity>? pendingDeposit;
  PosWalletOperationResultEntity? depositResult;
  int depositCalls = 0;
  int withdrawCalls = 0;
  int transferCalls = 0;
  int creditLimitCalls = 0;
  final List<double?> requestedCreditLimits = [];
  PosWalletOperationResultEntity? creditLimitResult;

  @override
  Future<PosWalletEntity> getWalletByNetworkAndPos({
    required int networkId,
    required int posId,
  }) async {
    return stubbedWallet!;
  }

  @override
  Future<PosWalletEntity> getWalletById(int walletId) async {
    return stubbedWallet!;
  }

  @override
  Future<PaginatedList<PosWalletLogEntity>> getWalletLogs({
    required int walletId,
    WalletOperationType? operationType,
    String? fromDate,
    String? toDate,
    String? search,
    String? cursor,
    int? perPage,
  }) async {
    capturedOperationType = operationType;
    requestedSearches.add(search);
    requestedCursors.add(cursor);
    if (logRequestError != null) throw logRequestError!;
    if (deferLogRequests) {
      final completer = Completer<PaginatedList<PosWalletLogEntity>>();
      pendingLogRequests.add(completer);
      return completer.future;
    }
    if (queuedLogPages.isNotEmpty) return queuedLogPages.removeAt(0);
    return stubbedLogs!;
  }

  @override
  Future<PosWalletOperationResultEntity> transferFromNetwork({
    required int networkId,
    required int posId,
    required double amount,
    String? statement,
  }) async {
    transferCalls++;
    return PosWalletOperationResultEntity(
      wallet: stubbedWallet!,
      message: 'تمت العملية بنجاح.',
    );
  }

  @override
  Future<PosWalletOperationResultEntity> deposit({
    required int walletId,
    required double amount,
    required String statement,
    String? logDate,
  }) async {
    depositCalls++;
    if (pendingDeposit != null) return pendingDeposit!.future;
    return depositResult ??
        PosWalletOperationResultEntity(
          wallet: stubbedWallet!,
          message: 'تمت العملية بنجاح.',
        );
  }

  @override
  Future<PosWalletOperationResultEntity> withdraw({
    required int walletId,
    required double amount,
    required String statement,
    String? logDate,
  }) async {
    withdrawCalls++;
    return PosWalletOperationResultEntity(
      wallet: stubbedWallet!,
      message: 'تمت العملية بنجاح.',
    );
  }

  @override
  Future<PosWalletOperationResultEntity> updateCreditLimit({
    required int walletId,
    required double? creditLimit,
  }) async {
    creditLimitCalls++;
    requestedCreditLimits.add(creditLimit);
    return creditLimitResult ??
        PosWalletOperationResultEntity(
          wallet: stubbedWallet!,
          message: 'تم تحديث السقف الائتماني.',
        );
  }
}

PosWalletEntity _wallet({required double balance}) => PosWalletEntity(
  walletId: 1,
  networkId: 10,
  posId: 20,
  walletUuid: 'WAL-1',
  walletBalance: balance,
  openingBalance: 0,
  currencyCode: 'YER',
  availableOverdraftCapacity: 0,
  totalPurchasingPower: balance,
  status: true,
  isOverdrawn: false,
  debitAmount: 0,
  creditAmount: balance > 0 ? balance : 0,
);

PosWalletLogEntity _log(int id) => PosWalletLogEntity(
  logId: id,
  walletId: 1,
  operationTypeRaw: 'DEPOSIT',
  amount: 100,
  balanceBefore: 0,
  balanceAfter: 100,
  balanceSnapshotSource: 'LIVE',
  currencyCode: 'YER',
  statement: 'اختبار حركة $id',
);

PosWalletStatementController _controller(MockPosWalletRepository repository) =>
    PosWalletStatementController(
      getPosWalletByNetworkAndPosUseCase: GetPosWalletByNetworkAndPosUseCase(
        repository,
      ),
      getPosWalletLogsUseCase: GetPosWalletLogsUseCase(repository),
      depositPosWalletUseCase: DepositPosWalletUseCase(repository),
      withdrawPosWalletUseCase: WithdrawPosWalletUseCase(repository),
      transferNetworkToPosWalletUseCase: TransferNetworkToPosWalletUseCase(
        repository,
      ),
      updatePosCreditLimitUseCase: UpdatePosCreditLimitUseCase(repository),
      initialNetworkId: 10,
      initialPosId: 20,
    );

void _grantNetworkPermissions(Iterable<String> permissions) {
  PermissionService.to.setWorkspaceContext(
    scope: RoleScope.network,
    tenantId: 10,
    roleKey: 'NETWORK_OWNER',
    permissions: permissions,
  );
}

void _grantPosPermissions(Iterable<String> permissions) {
  PermissionService.to.setWorkspaceContext(
    scope: RoleScope.pos,
    tenantId: 20,
    roleKey: 'POS_AGENT',
    permissions: permissions,
  );
}

void main() {
  group('POS Wallet Unified Enum & Parity Tests', () {
    test('AccountingStatus wire mapping & PresentationRegistry resolution', () {
      expect(
        AccountingStatus.fromWire('CREDIT'),
        equals(AccountingStatus.credit),
      );
      expect(
        AccountingStatus.fromWire('DEBIT'),
        equals(AccountingStatus.debit),
      );
      expect(AccountingStatus.fromWire('ZERO'), equals(AccountingStatus.zero));
      expect(
        AccountingStatus.fromWire('UNKNOWN'),
        equals(AccountingStatus.unknown),
      );
      expect(AccountingStatus.fromWire(null), equals(AccountingStatus.unknown));

      final creditPres = EnumPresentationRegistry.resolveAccountingStatus(
        AccountingStatus.credit,
      );
      expect(creditPres.tone, equals(SemanticTone.success));
      expect(creditPres.label, equals('دائن (له رصيد متاح)'));

      final debitPres = EnumPresentationRegistry.resolveAccountingStatus(
        AccountingStatus.debit,
      );
      expect(debitPres.tone, equals(SemanticTone.warning));
      expect(debitPres.label, equals('مدين (عليه مديونية للشبكة)'));
    });

    test(
      'WalletOperationType wire mapping & PresentationRegistry resolution',
      () {
        expect(
          WalletOperationType.fromWire('DEPOSIT'),
          equals(WalletOperationType.deposit),
        );
        expect(
          WalletOperationType.fromWire('WITHDRAW'),
          equals(WalletOperationType.withdraw),
        );
        expect(
          WalletOperationType.fromWire('OTHER'),
          equals(WalletOperationType.unknown),
        );

        final depositPres = EnumPresentationRegistry.resolveWalletOperationType(
          WalletOperationType.deposit,
        );
        expect(depositPres.tone, equals(SemanticTone.success));
        expect(depositPres.label, equals('إيداع'));

        final withdrawPres =
            EnumPresentationRegistry.resolveWalletOperationType(
              WalletOperationType.withdraw,
            );
        expect(withdrawPres.tone, equals(SemanticTone.danger));
        expect(withdrawPres.label, equals('سحب'));
      },
    );

    test('PosWalletEntity typed getters map to authoritative enums', () {
      const wallet = PosWalletEntity(
        walletId: 1,
        networkId: 10,
        posId: 20,
        walletUuid: 'WAL-123',
        walletBalance: 50000.0,
        openingBalance: 0.0,
        currencyCode: 'YER',
        availableOverdraftCapacity: 10000.0,
        totalPurchasingPower: 60000.0,
        status: true,
        accountingStatus: 'CREDIT',
        accountingStatusLabel: 'رصيد دائن متاح',
        isOverdrawn: false,
        debitAmount: 0.0,
        creditAmount: 50000.0,
      );

      expect(wallet.typedAccountingStatus, equals(AccountingStatus.credit));
      expect(wallet.isCredit, isTrue);
      expect(wallet.isDebit, isFalse);
      expect(
        EnumPresentationRegistry.resolveAccountingStatus(
          wallet.typedAccountingStatus,
          serverLabel: wallet.accountingStatusLabel,
        ).label,
        equals('رصيد دائن متاح'),
      );
      expect(
        EnumPresentationRegistry.resolveAccountingStatus(
          wallet.typedAccountingStatus,
          serverLabel: wallet.accountingStatusLabel,
        ).tone,
        equals(SemanticTone.success),
      );
    });

    test('PosWalletLogEntity typed getters map to authoritative enums', () {
      const log = PosWalletLogEntity(
        logId: 101,
        walletId: 1,
        operationTypeRaw: 'DEPOSIT',
        operationTypeLabel: 'إيداع نقدي',
        amount: 25000.0,
        balanceBefore: 0.0,
        balanceAfter: 25000.0,
        balanceSnapshotSource: 'LIVE',
        currencyCode: 'YER',
        statement: 'تغذية رصيد الحساب',
      );

      expect(log.typedOperationType, equals(WalletOperationType.deposit));
      expect(log.isDeposit, isTrue);
      expect(log.isWithdraw, isFalse);
      expect(
        EnumPresentationRegistry.resolveWalletOperationType(
          log.typedOperationType,
          serverLabel: log.operationTypeLabel,
        ).label,
        equals('إيداع نقدي'),
      );
      expect(
        EnumPresentationRegistry.resolveWalletOperationType(
          log.typedOperationType,
          serverLabel: log.operationTypeLabel,
        ).tone,
        equals(SemanticTone.success),
      );
    });

    test('PosWalletModel fromJson and toJson round-trip', () {
      final json = {
        'id': 1,
        'network_id': 10,
        'pos_id': 20,
        'wallet_uuid': 'WAL-UUID-1',
        'wallet_balance': '50000.00',
        'opening_balance': '0.00',
        'opening_balance_source': 'LIVE',
        'currency_code': 'YER',
        'credit_limit': '20000.00',
        'available_overdraft_capacity': '20000.00',
        'total_purchasing_power': '70000.00',
        'status': true,
        'accounting_status': 'CREDIT',
        'accounting_status_label': 'رصيد دائن',
        'is_overdrawn': false,
        'debit_amount': '0.00',
        'credit_amount': '50000.00',
        'network': {
          'id': 10,
          'network_name': 'شبكة الأمانة',
          'network_profile_logo': 'https://example.com/network.png',
        },
        'pos': {
          'id': 20,
          'pos_name': 'نقطة الأمل',
          'pos_profile_logo': 'https://example.com/pos.png',
        },
      };

      final model = PosWalletModel.fromJson(json);
      expect(model.walletId, equals(1));
      expect(model.networkId, equals(10));
      expect(model.posId, equals(20));
      expect(model.walletBalance, equals(50000.0));
      expect(model.creditLimit, equals(20000.0));
      expect(model.networkName, equals('شبكة الأمانة'));
      expect(model.posName, equals('نقطة الأمل'));
      expect(model.networkLogoUrl, equals('https://example.com/network.png'));
      expect(model.posLogoUrl, equals('https://example.com/pos.png'));
      expect(model.typedAccountingStatus, equals(AccountingStatus.credit));

      final serialized = model.toJson();
      expect(serialized['id'], equals(1));
      expect(serialized['currency_code'], equals('YER'));
      expect(serialized['accounting_status'], equals('CREDIT'));

      final incompleteJson = Map<String, dynamic>.from(json)
        ..remove('wallet_balance');
      expect(
        () => PosWalletModel.fromJson(incompleteJson),
        throwsFormatException,
      );
    });

    test('PosWalletLogModel fromJson and toJson round-trip', () {
      final json = {
        'id': 55,
        'wallet_id': 1,
        'log_operation_type': 'WITHDRAW',
        'log_operation_type_label': 'سحب مالي',
        'amount': '15000.00',
        'balance_before': '50000.00',
        'balance_after': '35000.00',
        'balance_snapshot_source': 'LIVE',
        'currency_code': 'YER',
        'statement': 'سداد فاتورة مشتريات',
        'log_date': '2026-11-22',
        'created_by': 7,
        'created_by_name': 'المسؤول المالي',
        'created_at': '2026-11-22 10:00:00',
      };

      final model = PosWalletLogModel.fromJson(json);
      expect(model.logId, equals(55));
      expect(model.walletId, equals(1));
      expect(model.amount, equals(15000.0));
      expect(model.typedOperationType, equals(WalletOperationType.withdraw));
      expect(model.isWithdraw, isTrue);

      final serialized = model.toJson();
      expect(serialized['id'], equals(55));
      expect(serialized['log_operation_type'], equals('WITHDRAW'));
    });

    test('UseCases delegate with strongly typed enums', () async {
      final mockRepo = MockPosWalletRepository();
      const testWallet = PosWalletEntity(
        walletId: 1,
        networkId: 10,
        posId: 20,
        walletUuid: 'WAL-1',
        walletBalance: 1000.0,
        openingBalance: 0.0,
        currencyCode: 'YER',
        availableOverdraftCapacity: 0.0,
        totalPurchasingPower: 1000.0,
        status: true,
        isOverdrawn: false,
        debitAmount: 0.0,
        creditAmount: 1000.0,
      );
      mockRepo.stubbedWallet = testWallet;
      mockRepo.stubbedLogs = const PaginatedList<PosWalletLogEntity>(items: []);

      final getWalletUseCase = GetPosWalletByNetworkAndPosUseCase(mockRepo);
      final wallet = await getWalletUseCase(networkId: 10, posId: 20);
      expect(wallet.walletId, equals(1));

      final getLogsUseCase = GetPosWalletLogsUseCase(mockRepo);
      await getLogsUseCase(
        walletId: 1,
        operationType: WalletOperationType.deposit,
      );
      expect(
        mockRepo.capturedOperationType,
        equals(WalletOperationType.deposit),
      );
    });
  });

  group('POS Wallet Statement Controller behavior', () {
    late MockPosWalletRepository repository;
    late PosWalletStatementController controller;

    setUp(() {
      repository = MockPosWalletRepository();
      repository.stubbedWallet = _wallet(balance: 1000);
      repository.stubbedLogs = PaginatedList<PosWalletLogEntity>(items: []);
      controller = _controller(repository);
      controller.wallet.value = repository.stubbedWallet;
      PermissionService.to.clear();
    });

    tearDown(() {
      controller.searchController.dispose();
      controller.recordAmountController.dispose();
      controller.recordStatementController.dispose();
      controller.creditLimitController.dispose();
      PermissionService.instance.clear();
    });

    testWidgets(
      'rejects duplicate concurrent record submissions while first request is pending',
      (tester) async {
        _grantPosPermissions([
          AppPermissions.posWalletsDeposit,
          AppPermissions.posWalletsWithdraw,
        ]);
        controller.prepareRecordSheet();
        final pending = Completer<PosWalletOperationResultEntity>();
        repository.pendingDeposit = pending;
        await tester.pumpWidget(
          MaterialApp(
            home: Form(key: controller.recordFormKey, child: const SizedBox()),
          ),
        );
        controller.recordAmountController.text = '100';
        controller.recordStatementController.text = 'إيداع اختباري';

        final firstSubmission = controller.submitRecord();
        await tester.pump();

        expect(controller.isSubmittingRecord.value, isTrue);
        expect(repository.depositCalls, 1);

        controller.selectRecordAction(PosWalletRecordAction.withdraw);
        expect(
          controller.selectedRecordAction.value,
          PosWalletRecordAction.deposit,
        );

        final secondSubmission = await controller.submitRecord();
        expect(secondSubmission, isFalse);
        expect(repository.depositCalls, 1);

        pending.complete(
          PosWalletOperationResultEntity(
            wallet: _wallet(balance: 1100),
            message: 'تم الإيداع.',
          ),
        );
        expect(await firstSubmission, isTrue);
        expect(controller.isSubmittingRecord.value, isFalse);
        expect(repository.depositCalls, 1);
      },
    );

    test(
      'wallet report editor sessions use independent tagged controllers',
      () async {
        CommercialBinding().dependencies();
        OperationalReportsBinding().dependencies();

        final workspaceController = Get.find<OperationalReportsController>();
        const firstTag = 'wallet-report-isolation-test-1';
        const secondTag = 'wallet-report-isolation-test-2';
        final firstController = Get.put<OperationalReportsController>(
          OperationalReportsBinding.createController(
            lockedReportType: OperationalReportType.posWallet,
          ),
          tag: firstTag,
        );
        final secondController = Get.put<OperationalReportsController>(
          OperationalReportsBinding.createController(
            lockedReportType: OperationalReportType.networkWallet,
          ),
          tag: secondTag,
        );

        try {
          expect(firstController, isNot(same(secondController)));
          expect(
            Get.find<OperationalReportsController>(tag: firstTag),
            same(firstController),
          );
          expect(
            Get.find<OperationalReportsController>(tag: secondTag),
            same(secondController),
          );

          expect(firstController.isReportTypeLocked, isTrue);
          expect(secondController.isReportTypeLocked, isTrue);
          expect(workspaceController.isReportTypeLocked, isFalse);

          firstController.selectedType.value = OperationalReportType.posWallet;
          await firstController.selectType(OperationalReportType.networkWallet);
          firstController.activeReportPane.value = 2;

          expect(
            firstController.selectedType.value,
            OperationalReportType.posWallet,
          );
          expect(secondController.selectedType.value, isNull);
          expect(secondController.activeReportPane.value, 0);
          expect(workspaceController.selectedType.value, isNull);
          expect(workspaceController.activeReportPane.value, 0);
        } finally {
          await Get.delete<OperationalReportsController>(
            tag: firstTag,
            force: true,
          );
          await Get.delete<OperationalReportsController>(
            tag: secondTag,
            force: true,
          );
          await Get.delete<OperationalReportsController>(force: true);
        }
      },
    );

    testWidgets(
      'record type selection stays inside the same sheet and preserves entered values',
      (tester) async {
        _grantPosPermissions([
          AppPermissions.posWalletsDeposit,
          AppPermissions.posWalletsWithdraw,
          AppPermissions.posWalletsTransferFromNetwork,
        ]);

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (context, child) => GetMaterialApp(
              theme: AppThemes.light,
              home: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () =>
                        PosWalletRecordSheet.show(context, controller),
                    child: const Text('فتح نموذج الحركة'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('فتح نموذج الحركة'));
        await tester.pumpAndSettle();

        expect(find.byType(CustomBottomSheet), findsOneWidget);
        expect(find.byType(CustomSegmentedBar), findsOneWidget);

        controller.recordAmountController.text = '275.50';
        controller.recordStatementController.text = 'تغذية اختبارية';
        await tester.tap(find.text('سحب مباشر'));
        await tester.pumpAndSettle();

        expect(find.byType(CustomBottomSheet), findsOneWidget);
        expect(find.byType(CustomSegmentedBar), findsOneWidget);
        expect(
          controller.selectedRecordAction.value,
          PosWalletRecordAction.withdraw,
        );
        expect(controller.recordAmountController.text, '275.50');
        expect(controller.recordStatementController.text, 'تغذية اختبارية');

        Get.back<void>();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'a newer search response wins when an older search request is still pending',
      (tester) async {
        repository.deferLogRequests = true;

        controller.onSearchChanged('قديم');
        await tester.pump(const Duration(milliseconds: 351));
        expect(repository.pendingLogRequests, hasLength(1));
        expect(repository.requestedSearches, ['قديم']);

        controller.onSearchChanged('حديث');
        await tester.pump(const Duration(milliseconds: 351));
        expect(repository.pendingLogRequests, hasLength(2));
        expect(repository.requestedSearches, ['قديم', 'حديث']);

        repository.pendingLogRequests[1].complete(
          PaginatedList<PosWalletLogEntity>(items: [_log(2)]),
        );
        await tester.pump();
        await tester.pump();

        expect(controller.logs.map((entry) => entry.logId), [2]);

        repository.pendingLogRequests[0].complete(
          PaginatedList<PosWalletLogEntity>(items: [_log(1)]),
        );
        await tester.pump();
        await tester.pump();

        expect(controller.logs.map((entry) => entry.logId), [2]);
        expect(controller.searchQuery.value, 'حديث');
      },
    );

    test(
      'cursor pagination appends unique rows and advances the cursor',
      () async {
        repository.queuedLogPages
          ..add(
            PaginatedList<PosWalletLogEntity>(
              items: [_log(1), _log(2)],
              nextCursor: 'cursor-page-2',
            ),
          )
          ..add(PaginatedList<PosWalletLogEntity>(items: [_log(2), _log(3)]));

        await controller.loadLogs(refresh: true);
        expect(repository.requestedCursors, [null]);
        expect(controller.nextCursor.value, 'cursor-page-2');
        expect(controller.hasMore.value, isTrue);
        expect(controller.logs.map((entry) => entry.logId), [1, 2]);

        await controller.loadMoreLogs();

        expect(repository.requestedCursors, [null, 'cursor-page-2']);
        expect(controller.logs.map((entry) => entry.logId), [1, 2, 3]);
        expect(controller.nextCursor.value, isNull);
        expect(controller.hasMore.value, isFalse);
        expect(controller.isLoadingMore.value, isFalse);
      },
    );

    test(
      'does not issue duplicate concurrent requests for the same cursor',
      () async {
        repository.deferLogRequests = true;
        controller.isLoadingLogs.value = false;
        controller.nextCursor.value = 'cursor-page-2';
        controller.hasMore.value = true;

        final firstRequest = controller.loadMoreLogs();
        final secondRequest = controller.loadMoreLogs();

        expect(repository.pendingLogRequests, hasLength(1));
        expect(repository.requestedCursors, ['cursor-page-2']);
        expect(controller.isLoadingMore.value, isTrue);

        repository.pendingLogRequests.single.complete(
          PaginatedList<PosWalletLogEntity>(items: [_log(2)]),
        );
        await Future.wait([firstRequest, secondRequest]);

        expect(controller.logs.map((entry) => entry.logId), [2]);
        expect(controller.isLoadingMore.value, isFalse);
      },
    );

    testWidgets(
      'updates the authoritative wallet balance after a successful record',
      (tester) async {
        _grantPosPermissions([AppPermissions.posWalletsDeposit]);
        controller.prepareRecordSheet();
        controller.isLoadingLogs.value = false;
        controller.isLoadingMore.value = false;
        repository.depositResult = PosWalletOperationResultEntity(
          wallet: _wallet(balance: 1250),
          log: _log(101),
          message: 'تم تحديث الرصيد من الخادم.',
        );
        await tester.pumpWidget(
          MaterialApp(
            home: Form(key: controller.recordFormKey, child: const SizedBox()),
          ),
        );
        controller.recordAmountController.text = '250';
        controller.recordStatementController.text = 'تغذية المحفظة';

        final success = await controller.submitRecord();

        expect(success, isTrue);
        expect(controller.wallet.value?.walletBalance, 1250);
        expect(controller.logs.map((entry) => entry.logId), [101]);
        expect(repository.depositCalls, 1);
        expect(repository.requestedCursors, isEmpty);
      },
    );

    test(
      'releases wallet loading before the first ledger request completes',
      () async {
        repository.deferLogRequests = true;
        controller.isLoading.value = true;

        final walletAndLedgerLoad = controller.loadWalletAndLogs();
        await Future<void>.delayed(Duration.zero);

        expect(controller.wallet.value, isNotNull);
        expect(controller.isLoading.value, isFalse);
        expect(controller.isLoadingLogs.value, isTrue);
        expect(repository.pendingLogRequests, hasLength(1));

        repository.pendingLogRequests.single.complete(
          PaginatedList<PosWalletLogEntity>(items: [_log(11)]),
        );
        await walletAndLedgerLoad;

        expect(controller.isLoading.value, isFalse);
        expect(controller.isLoadingLogs.value, isFalse);
        expect(controller.logs.map((entry) => entry.logId), [11]);
      },
    );

    test('keeps the previously loaded ledger visible when a background refresh fails', () async {
      controller.logs.assignAll([_log(7), _log(6)]);
      controller.isLoadingLogs.value = false;
      repository.logRequestError = StateError('temporary connection failure');

      await controller.loadLogs(refresh: true, preserveExisting: true);

      expect(controller.logs.map((entry) => entry.logId), [7, 6]);
      expect(controller.isLoadingLogs.value, isFalse);
      expect(controller.isPreservingLogs.value, isTrue);
      expect(controller.logsError.value, isNotNull);
    });

    test('starts the ledger shimmer immediately while keeping current rows visible', () async {
      repository.deferLogRequests = true;
      controller.logs.assignAll([_log(7), _log(6)]);
      controller.isLoadingLogs.value = false;

      final refresh = controller.loadLogs(
        refresh: true,
        preserveExisting: true,
      );

      expect(controller.isRefreshingLogs.value, isTrue);
      expect(controller.isLoadingLogs.value, isFalse);
      expect(controller.logs.map((entry) => entry.logId), [7, 6]);

      repository.pendingLogRequests.single.complete(
        PaginatedList<PosWalletLogEntity>(items: [_log(8), _log(7)]),
      );
      await refresh;

      expect(controller.isRefreshingLogs.value, isFalse);
      expect(controller.logs.map((entry) => entry.logId), [8, 7]);
    });

    testWidgets(
      'updates credit limit through the network-scoped permission and keeps backend message result',
      (tester) async {
        _grantNetworkPermissions([AppPermissions.posWalletsManageCreditLimit]);
        final updatedWallet = PosWalletEntity(
          walletId: 1,
          networkId: 10,
          posId: 20,
          walletUuid: 'WAL-1',
          walletBalance: 1000,
          openingBalance: 0,
          currencyCode: 'YER',
          creditLimit: 25000,
          availableOverdraftCapacity: 25000,
          totalPurchasingPower: 26000,
          status: true,
          isOverdrawn: false,
          debitAmount: 0,
          creditAmount: 1000,
        );
        repository.creditLimitResult = PosWalletOperationResultEntity(
          wallet: updatedWallet,
          message: 'اعتمد الخادم السقف الائتماني الجديد.',
        );
        await tester.pumpWidget(
          MaterialApp(
            home: Form(
              key: controller.creditLimitFormKey,
              child: const SizedBox(),
            ),
          ),
        );
        controller.creditLimitController.text = '25000';

        final success = await controller.submitCreditLimit();

        expect(success, isTrue);
        expect(repository.creditLimitCalls, 1);
        expect(repository.requestedCreditLimits, [25000]);
        expect(controller.wallet.value?.creditLimit, 25000);

        final changed = await controller.updateCreditLimit(30000);

        expect(changed, isTrue);
        expect(repository.creditLimitCalls, 2);
        expect(repository.requestedCreditLimits, [25000, 30000]);

        final removed = await controller.updateCreditLimit(null);

        expect(removed, isTrue);
        expect(repository.creditLimitCalls, 3);
        expect(repository.requestedCreditLimits, [25000, 30000, null]);
      },
    );

    test('does not call credit limit mutation without network management permission', () async {
      PermissionService.instance.clear();

      final success = await controller.updateCreditLimit(30000);

      expect(success, isFalse);
      expect(repository.creditLimitCalls, 0);
    });

    test(
      'does not expose or submit record actions without their permissions',
      () async {
        PermissionService.instance.clear();
        controller.prepareRecordSheet();

        expect(controller.availableRecordActions, isEmpty);
        expect(controller.selectedRecordAction.value, isNull);

        controller.selectRecordAction(PosWalletRecordAction.deposit);
        expect(controller.selectedRecordAction.value, isNull);

        final success = await controller.submitRecord();

        expect(success, isFalse);
        expect(repository.depositCalls, 0);
        expect(repository.withdrawCalls, 0);
        expect(repository.transferCalls, 0);
      },
    );

    test(
      'filters actions by permission and preserves form input when switching',
      () {
        _grantPosPermissions([
          AppPermissions.posWalletsDeposit,
          AppPermissions.posWalletsWithdraw,
        ]);
        controller.prepareRecordSheet();

        expect(controller.availableRecordActions, [
          PosWalletRecordAction.deposit,
          PosWalletRecordAction.withdraw,
        ]);
        expect(
          controller.selectedRecordAction.value,
          PosWalletRecordAction.deposit,
        );

        controller.recordAmountController.text = '275.50';
        controller.recordStatementController.text = 'إيداع تجريبي';

        controller.selectRecordAction(PosWalletRecordAction.withdraw);

        expect(
          controller.selectedRecordAction.value,
          PosWalletRecordAction.withdraw,
        );
        expect(controller.recordAmountController.text, '275.50');
        expect(controller.recordStatementController.text, 'إيداع تجريبي');
        expect(controller.selectedOperationType.value, isNull);

        controller.selectRecordAction(
          PosWalletRecordAction.transferFromNetwork,
        );
        expect(
          controller.selectedRecordAction.value,
          PosWalletRecordAction.withdraw,
        );
      },
    );
  });
}
