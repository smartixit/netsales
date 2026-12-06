import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/models/api_response.dart';
import 'package:netsales/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:netsales/features/billing/data/repositories/billing_repository_impl.dart';

void main() {
  group('BillingRepositoryImpl response handling', () {
    test('accepts a successful delete response without a data payload', () async {
      const serverMessage = 'تم حذف جهة اتصال حساب الفوترة.';
      final repository = BillingRepositoryImpl(
        _BillingRemoteDataSourceStub(
          deleteResponse: ApiResponse<Map<String, dynamic>>(
            success: true,
            message: serverMessage,
            data: null,
          ),
        ),
      );

      final result = await repository.deleteContact(14, 27);

      expect(result.data, isEmpty);
      expect(result.message, serverMessage);
    });

    test('surfaces the API failure message as an AppException', () async {
      const serverMessage = 'لا يمكن حذف جهة الاتصال الأساسية.';
      final repository = BillingRepositoryImpl(
        _BillingRemoteDataSourceStub(
          deleteResponse: ApiResponse<Map<String, dynamic>>(
            success: false,
            message: serverMessage,
          ),
        ),
      );

      await expectLater(
        repository.deleteContact(14, 27),
        throwsA(
          isA<AppException>().having(
            (error) => error.message,
            'message',
            serverMessage,
          ),
        ),
      );
    });
  });
}

class _BillingRemoteDataSourceStub implements BillingRemoteDataSource {
  const _BillingRemoteDataSourceStub({required this.deleteResponse});

  final ApiResponse<Map<String, dynamic>> deleteResponse;

  @override
  Future<ApiResponse<Map<String, dynamic>>> deleteContact(
    int accountId,
    int contactId,
  ) async => deleteResponse;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
