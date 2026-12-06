import 'package:netsales/features/billing/domain/entities/billing_credit_note_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_line_entity.dart';

class BillingInvoiceEntity {
  const BillingInvoiceEntity({
    required this.invoiceId,
    required this.invoiceNumber,
    required this.billingAccountId,
    required this.status,
    required this.currency,
    required this.totalMinor,
    required this.paidMinor,
    required this.creditedMinor,
    required this.remainingMinor,
    this.billingSubscriptionId,
    this.invoiceType,
    this.statusLabel,
    this.subtotalMinor = 0,
    this.discountMinor = 0,
    this.taxMinor = 0,
    this.subtotal,
    this.discount,
    this.tax,
    this.total,
    this.paid,
    this.credited,
    this.remaining,
    this.pendingPaymentMinor,
    this.pendingPayment,
    this.availableToSubmitMinor,
    this.availableToSubmit,
    this.canSubmitPayment = false,
    this.issuedOn,
    this.dueOn,
    this.periodStart,
    this.periodEnd,
    this.lines = const [],
    this.creditNotes = const [],
  });

  final int invoiceId;
  final String invoiceNumber;
  final int billingAccountId;
  final String status;
  final String? statusLabel;
  final BillingCurrencyEntity currency;
  final int totalMinor;
  final int paidMinor;
  final int creditedMinor;
  final int remainingMinor;
  final int? billingSubscriptionId;
  final String? invoiceType;
  final int subtotalMinor;
  final int discountMinor;
  final int taxMinor;
  final String? subtotal;
  final String? discount;
  final String? tax;
  final String? total;
  final String? paid;
  final String? credited;
  final String? remaining;
  final int? pendingPaymentMinor;
  final String? pendingPayment;
  final int? availableToSubmitMinor;
  final String? availableToSubmit;
  final bool canSubmitPayment;
  final String? issuedOn;
  final String? dueOn;
  final String? periodStart;
  final String? periodEnd;
  final List<BillingInvoiceLineEntity> lines;
  final List<BillingCreditNoteEntity> creditNotes;
}
