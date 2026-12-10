import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/models/api_response.dart';
import 'package:netsales/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:netsales/features/billing/data/models/billing_collection_query_model.dart';
import 'package:netsales/features/billing/data/repositories/billing_repository_impl.dart';
import 'package:netsales/features/billing/domain/entities/billing_collection_query_entity.dart';

void main() {
  group('Billing financial activity repository', () {
    test('maps payment resources and serializes typed collection query', () async {
      final remote = _FinancialActivityRemoteDataSource(
        paymentsResponse: _pageResponse([
          {
            'payment_id': 11,
            'payment_reference': 'PAY-0011',
            'invoice_id': 21,
            'billing_account_id': 3,
            'currency': _currency(),
            'amount_minor': 12500,
            'amount': '125.00',
            'status': 'verified',
            'status_label': 'تم الاعتماد',
          },
        ]),
      );

      final page = await BillingRepositoryImpl(remote).getPayments(
        3,
        const BillingCollectionQueryEntity(
          perPage: 40,
          cursor: 'payments-next',
          search: 'PAY-0011',
          status: 'verified',
        ),
      );

      expect(remote.paymentsAccountId, 3);
      expect(remote.paymentsQuery, {
        'per_page': 40,
        'cursor': 'payments-next',
        'search': 'PAY-0011',
        'status': 'verified',
      });
      expect(page.items, hasLength(1));
      expect(page.items.single.paymentId, 11);
      expect(page.items.single.statusLabel, 'تم الاعتماد');
      expect(page.items.single.currency.code, 'YER');
      expect(page.nextCursor, 'payments-cursor-2');
    });

    test('maps credit note resources into typed domain records', () async {
      final remote = _FinancialActivityRemoteDataSource(
        creditNotesResponse: _pageResponse([
          {
            'credit_note_id': 31,
            'credit_note_number': 'CN-0031',
            'invoice_id': 21,
            'invoice_number': 'INV-0021',
            'status': 'ISSUED',
            'reason': 'Returned items',
            'currency': _currency(),
            'total_minor': 25000,
            'total': '250.00',
            'applied_to_receivable_minor': 5000,
            'refundable_minor': 20000,
            'refunded_minor': 0,
            'issued_at': '2026-12-10 11:00:00',
          },
        ]),
      );

      final page = await BillingRepositoryImpl(remote).getCreditNotes(
        3,
        const BillingCollectionQueryEntity(search: 'CN-0031'),
      );

      expect(remote.creditNotesQuery, {
        'per_page': 25,
        'search': 'CN-0031',
      });
      expect(page.items, hasLength(1));
      expect(page.items.single.creditNoteId, 31);
      expect(page.items.single.total, '250.00');
      expect(page.items.single.currency?.code, 'YER');
      expect(page.nextCursor, 'payments-cursor-2');
    });

    test('maps refund resources into typed domain records', () async {
      final remote = _FinancialActivityRemoteDataSource(
        refundsResponse: _pageResponse([
          {
            'refund_id': 41,
            'refund_reference': 'REF-0041',
            'payment_id': 11,
            'payment_reference': 'PAY-0011',
            'invoice_id': 21,
            'invoice_number': 'INV-0021',
            'credit_note_number': 'CN-0031',
            'currency': _currency(),
            'amount_minor': 7500,
            'amount': '75.00',
            'status': 'COMPLETED',
            'reason': 'Customer refund',
            'processed_at': '2026-12-10 12:00:00',
          },
        ]),
      );

      final page = await BillingRepositoryImpl(remote).getRefunds(
        3,
        const BillingCollectionQueryEntity(status: 'COMPLETED'),
      );

      expect(remote.refundsQuery, {
        'per_page': 25,
        'status': 'COMPLETED',
      });
      expect(page.items, hasLength(1));
      expect(page.items.single.refundId, 41);
      expect(page.items.single.paymentReference, 'PAY-0011');
      expect(page.items.single.amount, '75.00');
      expect(page.items.single.currency.code, 'YER');
      expect(page.nextCursor, 'payments-cursor-2');
    });
  });
}

ApiResponse<Map<String, dynamic>> _pageResponse(List<Map<String, dynamic>> rows) =>
    ApiResponse<Map<String, dynamic>>(
      success: true,
      message: 'تم تحميل السجلات.',
      data: {
        'data': {
          'data': rows,
          'links': {'next': '/api/v1/billing/financial-activity?cursor=payments-cursor-2'},
        },
      },
    );

Map<String, dynamic> _currency() => {
  'currency_id': 1,
  'code': 'YER',
  'name': 'Yemeni Rial',
  'decimal_places': 2,
  'is_active': true,
};

class _FinancialActivityRemoteDataSource implements BillingRemoteDataSource {
  _FinancialActivityRemoteDataSource({
    this.paymentsResponse,
    this.creditNotesResponse,
    this.refundsResponse,
  });

  final ApiResponse<Map<String, dynamic>>? paymentsResponse;
  final ApiResponse<Map<String, dynamic>>? creditNotesResponse;
  final ApiResponse<Map<String, dynamic>>? refundsResponse;

  int? paymentsAccountId;
  Map<String, dynamic>? paymentsQuery;
  Map<String, dynamic>? creditNotesQuery;
  Map<String, dynamic>? refundsQuery;

  @override
  Future<ApiResponse<Map<String, dynamic>>> getPayments(
    int accountId,
    Map<String, dynamic> query,
  ) async {
    paymentsAccountId = accountId;
    paymentsQuery = query;
    return paymentsResponse!;
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> getCreditNotes(
    int accountId,
    Map<String, dynamic> query,
  ) async {
    creditNotesQuery = query;
    return creditNotesResponse!;
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> getRefunds(
    int accountId,
    Map<String, dynamic> query,
  ) async {
    refundsQuery = query;
    return refundsResponse!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
