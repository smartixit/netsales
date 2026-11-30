import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/constants/api_constants.dart';
import 'package:netsales/core/models/api_response.dart';
import 'package:netsales/core/services/api_service.dart';
import 'package:netsales/features/wallet/data/datasources/network_wallet_remote_data_source_impl.dart';
import 'package:netsales/features/wallet/data/models/network_wallet_log_model.dart';
import 'package:netsales/features/wallet/data/models/network_wallet_model.dart';

class _FakeApiService implements ApiService {
  _FakeApiService(this.body);

  final Map<String, dynamic> body;
  String? requestedEndpoint;
  Map<String, dynamic>? requestedQuery;

  @override
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic json)? fromJson,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    requestedEndpoint = endpoint;
    requestedQuery = queryParameters;

    if (fromJson == null) {
      return ApiResponse<T>.fromSimpleJson(body, statusCode: 200);
    }

    return ApiResponse<T>.fromJson(body, fromJson, statusCode: 200);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> _walletJson() => {
  'wallet_id': 17,
  'network_id': 9,
  'wallet_uuid': 'NET-WAL-00017',
  'wallet_balance': '125000.00',
  'opening_balance': '25000.00',
  'opening_balance_source': 'INITIAL',
  'currency_code': 'YER',
  'status': true,
  'network': {'network_name': 'شبكة الاختبار'},
};

Map<String, dynamic> _logJson() => {
  'log_id': 71,
  'wallet_id': 17,
  'log_operation': 'DEPOSIT',
  'log_operation_label': 'إيداع',
  'log_amount': '5000.00',
  'balance_before': '120000.00',
  'balance_after': '125000.00',
  'balance_snapshot_source': 'LIVE',
  'currency_code': 'YER',
  'log_statement': 'قيد اختباري',
  'log_date': '2026-11-30 10:00:00',
};

void main() {
  group('NetworkWalletRemoteDataSourceImpl response parsing', () {
    test('parses the network wallet from the API envelope data', () async {
      final api = _FakeApiService({
        'success': true,
        'message': 'تم استرجاع المحفظة',
        'data': _walletJson(),
      });
      final dataSource = NetworkWalletRemoteDataSourceImpl(api);

      final response = await dataSource.getWalletByNetworkId(9);

      expect(api.requestedEndpoint, ApiConstants.networkWalletByNetwork(9));
      expect(response.success, isTrue);
      expect(response.statusCode, 200);
      expect(response.data, isA<NetworkWalletModel>());
      expect(response.data?.walletId, 17);
      expect(response.data?.networkName, 'شبكة الاختبار');
    });

    test('parses a wallet by its wallet identifier', () async {
      final api = _FakeApiService({
        'success': true,
        'message': 'تم استرجاع المحفظة',
        'data': _walletJson(),
      });
      final dataSource = NetworkWalletRemoteDataSourceImpl(api);

      final response = await dataSource.getWalletById(17);

      expect(api.requestedEndpoint, '/network-wallets/17');
      expect(response.data?.walletId, 17);
    });

    test('parses ledger rows and preserves cursor metadata', () async {
      final query = <String, dynamic>{
        'log_operation': 'DEPOSIT',
        'cursor': 'cursor-page-2',
        'per_page': 25,
      };
      final api = _FakeApiService({
        'success': true,
        'message': 'تم استرجاع القيود',
        'data': [_logJson()],
        'next_cursor': 'next-page',
        'prev_cursor': 'previous-page',
      });
      final dataSource = NetworkWalletRemoteDataSourceImpl(api);

      final response = await dataSource.getWalletLogs(17, query: query);

      expect(api.requestedEndpoint, ApiConstants.networkWalletLogs(17));
      expect(api.requestedQuery, query);
      expect(response.success, isTrue);
      expect(response.data, hasLength(1));
      expect(response.data?.single, isA<NetworkWalletLogModel>());
      expect(response.data?.single.logId, 71);
      expect(response.data?.single.amount, 5000);
      expect(response.nextCursor, 'next-page');
      expect(response.prevCursor, 'previous-page');
    });
  });
}
