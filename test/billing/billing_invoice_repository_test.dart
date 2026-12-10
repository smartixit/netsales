import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/models/api_response.dart';
import 'package:netsales/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:netsales/features/billing/data/repositories/billing_repository_impl.dart';
import 'package:netsales/features/billing/data/models/billing_invoice_query_model.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_query_entity.dart';

void main() {
  group('Billing invoice repository', () {
    test('maps cursor-paginated invoices into typed domain records', () async {
      final remote = _InvoiceRemoteDataSource(
        invoicesResponse: ApiResponse<Map<String, dynamic>>(
          success: true,
          message: 'تم تحميل الفواتير.',
          data: {
            'data': {
              'data': [_invoiceJson()],
              'links': {'next': '/api/v1/billing/invoices?cursor=cursor-next'},
            },
          },
        ),
      );
      final repository = BillingRepositoryImpl(remote);

      final page = await repository.getInvoices(
        8,
        const BillingInvoiceQueryEntity(
          perPage: 40,
          cursor: 'cursor-current',
          search: 'INV-0008',
          status: 'OPEN',
        ),
      );

      expect(remote.invoiceQuery?.perPage, 40);
      expect(remote.invoiceQuery?.cursor, 'cursor-current');
      expect(remote.invoiceQuery?.search, 'INV-0008');
      expect(remote.invoiceQuery?.status, 'OPEN');
      expect(remote.invoiceQuery?.toQueryParameters(), {
        'per_page': 40,
        'cursor': 'cursor-current',
        'search': 'INV-0008',
        'status': 'OPEN',
      });
      expect(page.items, hasLength(1));
      expect(page.items.single, isA<BillingInvoiceEntity>());
      expect(page.items.single.invoiceId, 42);
      expect(page.items.single.currency.code, 'YER');
      expect(page.items.single.currency.decimalPlaces, 3);
      expect(page.items.single.availableToSubmitMinor, 540000);
      expect(page.items.single.canSubmitPayment, isTrue);
      expect(page.nextCursor, 'cursor-next');
    });

    test(
      'uses response-level pagination metadata when no paginator links exist',
      () async {
        final repository = BillingRepositoryImpl(
          _InvoiceRemoteDataSource(
            invoicesResponse: ApiResponse<Map<String, dynamic>>(
              success: true,
              message: 'تم تحميل الفواتير.',
              data: {
                'data': [_invoiceJson()],
              },
              nextCursor: 'metadata-cursor',
            ),
          ),
        );

        final page = await repository.getInvoices(
          8,
          const BillingInvoiceQueryEntity(),
        );

        expect(page.nextCursor, 'metadata-cursor');
      },
    );

    test('maps payment methods into typed domain entities', () async {
      final repository = BillingRepositoryImpl(
        _InvoiceRemoteDataSource(
          paymentMethodsResponse: ApiResponse<Map<String, dynamic>>(
            success: true,
            message: 'تم تحميل وسائل الدفع.',
            data: {
              'data': [
                {
                  'payment_method_id': 9,
                  'method_key': 'bank_transfer',
                  'name': 'تحويل بنكي',
                  'method_type': 'BANK_TRANSFER',
                  'requires_proof': true,
                  'is_active': true,
                  'instructions': ['أرفق إشعار التحويل', 'اكتب رقم المرجع'],
                  'currencies': [
                    {
                      'currency_id': 3,
                      'code': 'YER',
                      'name': 'الريال اليمني',
                      'decimal_places': 2,
                    },
                  ],
                },
              ],
            },
          ),
        ),
      );

      final methods = await repository.getPaymentMethods(8);

      expect(methods, hasLength(1));
      expect(methods.single.paymentMethodId, 9);
      expect(methods.single.requiresProof, isTrue);
      expect(methods.single.instructions, [
        'أرفق إشعار التحويل',
        'اكتب رقم المرجع',
      ]);
      expect(methods.single.currencies.single.code, 'YER');
    });

    test(
      'maps invoice detail, lines and credit notes without transport maps',
      () async {
        final repository = BillingRepositoryImpl(
          _InvoiceRemoteDataSource(
            invoiceResponse: ApiResponse<Map<String, dynamic>>(
              success: true,
              message: 'تم تحميل تفاصيل الفاتورة.',
              data: {'data': _invoiceJson(includeDetails: true)},
            ),
          ),
        );

        final invoice = await repository.getInvoice(42);

        expect(invoice.invoiceId, 42);
        expect(invoice.lines, hasLength(1));
        expect(invoice.lines.single.description, 'اشتراك شهري');
        expect(invoice.lines.single.totalMinor, 660000);
        expect(invoice.creditNotes, hasLength(1));
        expect(invoice.creditNotes.single.creditNoteNumber, 'CN-0003');
        expect(invoice.creditNotes.single.appliedToReceivableMinor, 10000);
      },
    );

    test(
      'surfaces the server error message for invoice collection failures',
      () async {
        const message = 'تعذر الوصول إلى فواتير الحساب.';
        final repository = BillingRepositoryImpl(
          _InvoiceRemoteDataSource(
            invoicesResponse: ApiResponse<Map<String, dynamic>>(
              success: false,
              message: message,
            ),
          ),
        );

        await expectLater(
          repository.getInvoices(8, const BillingInvoiceQueryEntity()),
          throwsA(
            isA<AppException>().having(
              (error) => error.message,
              'message',
              message,
            ),
          ),
        );
      },
    );

    test('rejects a malformed cursor envelope instead of silently returning an empty list', () async {
      final repository = BillingRepositoryImpl(
        _InvoiceRemoteDataSource(
          invoicesResponse: ApiResponse<Map<String, dynamic>>(
            success: true,
            message: 'تم تحميل الفواتير.',
            data: {
              'data': {
                'links': {'next': null},
              },
            },
          ),
        ),
      );

      await expectLater(
        repository.getInvoices(8, const BillingInvoiceQueryEntity()),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            'BILLING_INVOICE_PAGE_INVALID',
          ),
        ),
      );
    });
  });
}

Map<String, dynamic> _invoiceJson({bool includeDetails = false}) => {
  'invoice_id': 42,
  'invoice_number': 'INV-0042',
  'billing_account_id': 8,
  'status': 'OPEN',
  'status_label': 'مستحقة',
  'currency': {
    'currency_id': 3,
    'code': 'YER',
    'name': 'الريال اليمني',
    'decimal_places': 3,
    'is_active': true,
  },
  'subtotal_minor': 660000,
  'discount_minor': 0,
  'tax_minor': 0,
  'total_minor': 660000,
  'paid_minor': 100000,
  'credited_minor': 0,
  'remaining_minor': 560000,
  'pending_payment_minor': 20000,
  'available_to_submit_minor': 540000,
  'can_submit_payment': true,
  'subtotal': '660.000',
  'discount': '0.000',
  'tax': '0.000',
  'total': '660.000',
  'paid': '100.000',
  'credited': '0.000',
  'remaining': '560.000',
  'pending_payment': '20.000',
  'available_to_submit': '540.000',
  'issued_on': '2026-12-01',
  'due_on': '2026-12-15',
  if (includeDetails) ...{
    'period_start': '2026-12-01',
    'period_end': '2027-01-01',
    'lines': [
      {
        'invoice_line_id': 101,
        'description': 'اشتراك شهري',
        'line_type': 'SUBSCRIPTION',
        'quantity': '1',
        'unit_amount_minor': 660000,
        'subtotal_minor': 660000,
        'discount_minor': 0,
        'tax_minor': 0,
        'total_minor': 660000,
        'unit_amount': '660.000',
        'subtotal': '660.000',
        'discount': '0.000',
        'tax': '0.000',
        'total': '660.000',
      },
    ],
    'credit_notes': [
      {
        'credit_note_id': 3,
        'credit_note_number': 'CN-0003',
        'status': 'ISSUED',
        'total_minor': 10000,
        'applied_to_receivable_minor': 10000,
        'refundable_minor': 0,
        'refunded_minor': 0,
        'invoice_id': 42,
        'total': '10.000',
        'applied_to_receivable': '10.000',
        'refundable': '0.000',
        'refunded': '0.000',
        'issued_at': '2026-12-03',
      },
    ],
  },
};

class _InvoiceRemoteDataSource implements BillingRemoteDataSource {
  _InvoiceRemoteDataSource({
    this.invoicesResponse,
    this.invoiceResponse,
    this.paymentMethodsResponse,
  });

  final ApiResponse<Map<String, dynamic>>? invoicesResponse;
  final ApiResponse<Map<String, dynamic>>? invoiceResponse;
  final ApiResponse<Map<String, dynamic>>? paymentMethodsResponse;
  BillingInvoiceQueryModel? invoiceQuery;

  @override
  Future<ApiResponse<Map<String, dynamic>>> getInvoices(
    int accountId,
    BillingInvoiceQueryModel query,
  ) async {
    invoiceQuery = query;
    return invoicesResponse ??
        ApiResponse<Map<String, dynamic>>(
          success: true,
          message: 'تم تحميل الفواتير.',
          data: <String, dynamic>{'data': <Map<String, dynamic>>[]},
        );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> getInvoice(int invoiceId) async =>
      invoiceResponse ??
      ApiResponse<Map<String, dynamic>>(
        success: true,
        message: 'تم تحميل الفاتورة.',
        data: <String, dynamic>{'data': <String, dynamic>{}},
      );

  @override
  Future<ApiResponse<Map<String, dynamic>>> getPaymentMethods(
    int accountId,
  ) async =>
      paymentMethodsResponse ??
      ApiResponse<Map<String, dynamic>>(
        success: true,
        message: 'تم تحميل وسائل الدفع.',
        data: <String, dynamic>{'data': <Map<String, dynamic>>[]},
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
