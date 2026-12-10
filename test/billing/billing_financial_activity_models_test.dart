import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/billing/data/models/billing_credit_note_model.dart';
import 'package:netsales/features/billing/data/models/billing_cursor_page_model.dart';
import 'package:netsales/features/billing/data/models/billing_payment_model.dart';
import 'package:netsales/features/billing/data/models/billing_refund_model.dart';

void main() {
  const currency = <String, dynamic>{
    'currency_id': 1,
    'code': 'YER',
    'name': 'Yemeni Rial',
    'decimal_places': 2,
    'is_active': true,
  };

  group('Billing financial activity models', () {
    test('maps payment resource fields and nested payment method', () {
      final payment = BillingPaymentModel.fromJson({
        'payment_id': 11,
        'payment_reference': 'PAY-0011',
        'invoice_id': 21,
        'invoice_number': 'INV-0021',
        'billing_account_id': 3,
        'currency': currency,
        'amount_minor': 12500,
        'amount': '125.00',
        'status': 'verified',
        'status_label': 'تم الاعتماد',
        'payment_method': {
          'payment_method_id': 5,
          'method_key': 'cash',
          'name': 'Cash',
        },
        'external_reference': 'EXT-11',
        'received_at': '2026-12-10 10:00:00',
        'verified_at': '2026-12-10 10:05:00',
        'review_note': 'Approved',
      });

      expect(payment.paymentId, 11);
      expect(payment.paymentReference, 'PAY-0011');
      expect(payment.invoiceNumber, 'INV-0021');
      expect(payment.amountMinor, 12500);
      expect(payment.amount, '125.00');
      expect(payment.statusLabel, 'تم الاعتماد');
      expect(payment.currency.code, 'YER');
      expect(payment.paymentMethod?.name, 'Cash');
      expect(payment.externalReference, 'EXT-11');
      expect(payment.receivedAt, '2026-12-10 10:00:00');
      expect(payment.verifiedAt, '2026-12-10 10:05:00');
    });

    test('maps credit note resource fields and nullable currency', () {
      final creditNote = BillingCreditNoteModel.fromJson({
        'credit_note_id': 31,
        'credit_note_number': 'CN-0031',
        'invoice_id': 21,
        'invoice_number': 'INV-0021',
        'status': 'issued',
        'reason': 'Returned items',
        'currency': currency,
        'total_minor': 25000,
        'total': '250.00',
        'applied_to_receivable_minor': 5000,
        'refundable_minor': 20000,
        'refunded_minor': 0,
        'issued_at': '2026-12-10 11:00:00',
      });

      expect(creditNote.creditNoteId, 31);
      expect(creditNote.creditNoteNumber, 'CN-0031');
      expect(creditNote.invoiceNumber, 'INV-0021');
      expect(creditNote.totalMinor, 25000);
      expect(creditNote.total, '250.00');
      expect(creditNote.appliedToReceivableMinor, 5000);
      expect(creditNote.refundableMinor, 20000);
      expect(creditNote.currency?.code, 'YER');
      expect(creditNote.issuedAt, '2026-12-10 11:00:00');
    });

    test('maps refund resource fields and optional related references', () {
      final refund = BillingRefundModel.fromJson({
        'refund_id': 41,
        'refund_reference': 'REF-0041',
        'payment_id': 11,
        'payment_reference': 'PAY-0011',
        'invoice_id': 21,
        'invoice_number': 'INV-0021',
        'credit_note_number': 'CN-0031',
        'currency': currency,
        'amount_minor': 7500,
        'amount': '75.00',
        'status': 'processed',
        'reason': 'Customer refund',
        'processed_at': '2026-12-10 12:00:00',
      });

      expect(refund.refundId, 41);
      expect(refund.refundReference, 'REF-0041');
      expect(refund.paymentReference, 'PAY-0011');
      expect(refund.invoiceId, 21);
      expect(refund.creditNoteNumber, 'CN-0031');
      expect(refund.amountMinor, 7500);
      expect(refund.amount, '75.00');
      expect(refund.currency.code, 'YER');
      expect(refund.processedAt, '2026-12-10 12:00:00');
    });

    test('maps Laravel cursor envelope into a typed payment page', () {
      final page = BillingCursorPageModel.fromJson({
        'data': {
          'data': [
            {
              'payment_id': 11,
              'payment_reference': 'PAY-0011',
              'invoice_id': 21,
              'billing_account_id': 3,
              'currency': currency,
              'amount_minor': 12500,
              'amount': '125.00',
              'status': 'verified',
            },
          ],
          'next_cursor': 'payment-cursor-2',
        },
      }, mapItem: BillingPaymentModel.fromJson);

      expect(page.items, hasLength(1));
      expect(page.items.single, isA<BillingPaymentModel>());
      expect(page.items.single.paymentId, 11);
      expect(page.nextCursor, 'payment-cursor-2');
    });
  });
}
