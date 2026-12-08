import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/models/api_response.dart';
import 'package:netsales/features/wallet/data/datasources/pos_wallet_remote_data_source.dart';
import 'package:netsales/features/wallet/data/models/pos_wallet_log_model.dart';
import 'package:netsales/features/wallet/data/models/pos_wallet_model.dart';
import 'package:netsales/features/wallet/data/repositories/pos_wallet_repository_impl.dart';

class _FakePosWalletRemoteDataSource implements PosWalletRemoteDataSource {
  ApiResponse<Map<String, dynamic>>? depositResponse;
  ApiResponse<Map<String, dynamic>>? withdrawResponse;
  ApiResponse<Map<String, dynamic>>? transferResponse;

  @override
  Future<ApiResponse<Map<String, dynamic>>> deposit(
    int walletId,
    Map<String, dynamic> data,
  ) async => depositResponse!;

  @override
  Future<ApiResponse<PosWalletModel>> getWalletById(int walletId) =>
      throw UnimplementedError();

  @override
  Future<ApiResponse<PosWalletModel>> getWalletByNetworkAndPos(
    int networkId,
    int posId,
  ) => throw UnimplementedError();

  @override
  Future<ApiResponse<List<PosWalletLogModel>>> getWalletLogs(
    int walletId, {
    Map<String, dynamic>? query,
  }) => throw UnimplementedError();

  @override
  Future<ApiResponse<Map<String, dynamic>>> transferFromNetwork(
    Map<String, dynamic> data,
  ) async => transferResponse!;

  @override
  Future<ApiResponse<Map<String, dynamic>>> withdraw(
    int walletId,
    Map<String, dynamic> data,
  ) async => withdrawResponse!;

  @override
  Future<ApiResponse<PosWalletModel>> updateCreditLimit(
    int walletId,
    Map<String, dynamic> data,
  ) => throw UnimplementedError();
}

Map<String, dynamic> _walletJson() => {
  'wallet_id': 1,
  'network_id': 10,
  'pos_id': 20,
  'wallet_uuid': 'WAL-1',
  'wallet_balance': '1250.00',
  'opening_balance': '0.00',
  'currency_code': 'YER',
  'available_overdraft_capacity': '0.00',
  'total_purchasing_power': '1250.00',
  'status': true,
  'is_overdrawn': false,
  'debit_amount': '0.00',
  'credit_amount': '1250.00',
};

Map<String, dynamic> _logJson({
  required int logId,
  required String operation,
}) => {
  'log_id': logId,
  'wallet_id': 1,
  'log_operation_type': operation,
  'log_operation_type_label': operation,
  'log_amount': '250.00',
  'balance_before': '1000.00',
  'balance_after': '1250.00',
  'balance_snapshot_source': 'LIVE',
  'currency_code': 'YER',
  'log_statement': 'اختبار حركة المحفظة',
  'log_date': '2026-12-08 10:00:00',
  'created_by': 7,
};

void main() {
  group('POS wallet mutation response mapping', () {
    late _FakePosWalletRemoteDataSource remoteDataSource;
    late PosWalletRepositoryImpl repository;

    setUp(() {
      remoteDataSource = _FakePosWalletRemoteDataSource();
      repository = PosWalletRepositoryImpl(remoteDataSource);
    });

    test('deposit retains the created log returned by the API', () async {
      remoteDataSource.depositResponse = ApiResponse<Map<String, dynamic>>(
        success: true,
        message: 'تم الإيداع.',
        data: {
          'wallet': _walletJson(),
          'log': _logJson(logId: 101, operation: 'DEPOSIT'),
        },
      );

      final result = await repository.deposit(
        walletId: 1,
        amount: 250,
        statement: 'اختبار حركة المحفظة',
      );

      expect(result.wallet.walletBalance, 1250);
      expect(result.log?.logId, 101);
      expect(result.log?.operationTypeRaw, 'DEPOSIT');
    });

    test('withdraw retains the created log returned by the API', () async {
      remoteDataSource.withdrawResponse = ApiResponse<Map<String, dynamic>>(
        success: true,
        message: 'تم السحب.',
        data: {
          'wallet': _walletJson(),
          'log': _logJson(logId: 102, operation: 'WITHDRAW'),
        },
      );

      final result = await repository.withdraw(
        walletId: 1,
        amount: 250,
        statement: 'اختبار حركة المحفظة',
      );

      expect(result.wallet.walletBalance, 1250);
      expect(result.log?.logId, 102);
      expect(result.log?.operationTypeRaw, 'WITHDRAW');
    });

    test('network transfer maps the POS wallet and POS ledger entry', () async {
      remoteDataSource.transferResponse = ApiResponse<Map<String, dynamic>>(
        success: true,
        message: 'تم التحويل.',
        data: {
          'network_wallet': {'wallet_id': 9},
          'pos_wallet': _walletJson(),
          'network_log': {'log_id': 201},
          'pos_log': _logJson(logId: 103, operation: 'DEPOSIT'),
        },
      );

      final result = await repository.transferFromNetwork(
        networkId: 10,
        posId: 20,
        amount: 250,
        statement: 'تغذية من خزينة الشبكة',
      );

      expect(result.wallet.walletId, 1);
      expect(result.wallet.walletBalance, 1250);
      expect(result.log?.logId, 103);
    });
  });
}
