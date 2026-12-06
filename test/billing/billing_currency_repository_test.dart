import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/models/api_response.dart';
import 'package:netsales/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:netsales/features/billing/data/repositories/billing_repository_impl.dart';
import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';

void main() {
  test('maps server currency records into domain entities', () async {
    final repository = BillingRepositoryImpl(_CurrencyRemoteDataSource());

    final currencies = await repository.getCurrencies();

    expect(currencies, hasLength(1));
    expect(currencies.single, isA<BillingCurrencyEntity>());
    expect(currencies.single.currencyId, 3);
    expect(currencies.single.code, 'YER');
    expect(currencies.single.decimalPlaces, 2);
  });
}

class _CurrencyRemoteDataSource implements BillingRemoteDataSource {
  @override
  Future<ApiResponse<Map<String, dynamic>>> getCurrencies() async {
    return ApiResponse<Map<String, dynamic>>(
      success: true,
      message: 'تم تحميل العملات.',
      data: {
        'data': [
          {
            'currency_id': 3,
            'code': 'YER',
            'name': 'Yemeni Rial',
            'decimal_places': 2,
            'is_active': true,
          },
        ],
      },
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
