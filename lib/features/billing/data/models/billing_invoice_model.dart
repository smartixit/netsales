import 'package:netsales/features/billing/data/models/billing_credit_note_model.dart';
import 'package:netsales/features/billing/data/models/billing_currency_model.dart';
import 'package:netsales/features/billing/data/models/billing_invoice_line_model.dart';
import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_entity.dart';

class BillingInvoiceModel extends BillingInvoiceEntity {
  const BillingInvoiceModel({
    required super.invoiceId,
    required super.invoiceNumber,
    required super.billingAccountId,
    required super.status,
    required super.currency,
    required super.totalMinor,
    required super.paidMinor,
    required super.creditedMinor,
    required super.remainingMinor,
    super.billingSubscriptionId,
    super.invoiceType,
    super.statusLabel,
    super.subtotalMinor,
    super.discountMinor,
    super.taxMinor,
    super.subtotal,
    super.discount,
    super.tax,
    super.total,
    super.paid,
    super.credited,
    super.remaining,
    super.pendingPaymentMinor,
    super.pendingPayment,
    super.availableToSubmitMinor,
    super.availableToSubmit,
    super.canSubmitPayment,
    super.issuedOn,
    super.dueOn,
    super.periodStart,
    super.periodEnd,
    super.lines,
    super.creditNotes,
  });

  factory BillingInvoiceModel.fromJson(Map<String, dynamic> json) {
    final lines = BillingModelValues.maps(json['lines'])
        .map(BillingInvoiceLineModel.fromJson)
        .toList(growable: false);
    final notes = BillingModelValues.maps(json['credit_notes'])
        .map(BillingCreditNoteModel.fromJson)
        .toList(growable: false);

    return BillingInvoiceModel(
      invoiceId: BillingModelValues.integer(json['invoice_id']),
      invoiceNumber: BillingModelValues.requiredString(json['invoice_number']),
      billingAccountId: BillingModelValues.integer(
        json['billing_account_id'],
      ),
      status: BillingModelValues.requiredString(json['status']),
      statusLabel: BillingModelValues.string(json['status_label']),
      currency: BillingCurrencyModel.fromJson(
        BillingModelValues.map(json['currency']),
      ),
      totalMinor: BillingModelValues.integer(json['total_minor']),
      paidMinor: BillingModelValues.integer(json['paid_minor']),
      creditedMinor: BillingModelValues.integer(json['credited_minor']),
      remainingMinor: BillingModelValues.integer(json['remaining_minor']),
      billingSubscriptionId: json['billing_subscription_id'] == null
          ? null
          : BillingModelValues.integer(json['billing_subscription_id']),
      invoiceType: BillingModelValues.string(json['invoice_type']),
      subtotalMinor: BillingModelValues.integer(json['subtotal_minor']),
      discountMinor: BillingModelValues.integer(json['discount_minor']),
      taxMinor: BillingModelValues.integer(json['tax_minor']),
      subtotal: BillingModelValues.string(json['subtotal']),
      discount: BillingModelValues.string(json['discount']),
      tax: BillingModelValues.string(json['tax']),
      total: BillingModelValues.string(json['total']),
      paid: BillingModelValues.string(json['paid']),
      credited: BillingModelValues.string(json['credited']),
      remaining: BillingModelValues.string(json['remaining']),
      pendingPaymentMinor: json['pending_payment_minor'] == null
          ? null
          : BillingModelValues.integer(json['pending_payment_minor']),
      pendingPayment: BillingModelValues.string(json['pending_payment']),
      availableToSubmitMinor: json['available_to_submit_minor'] == null
          ? null
          : BillingModelValues.integer(json['available_to_submit_minor']),
      availableToSubmit: BillingModelValues.string(
        json['available_to_submit'],
      ),
      canSubmitPayment: BillingModelValues.boolean(
        json['can_submit_payment'],
      ),
      issuedOn: BillingModelValues.string(json['issued_on']),
      dueOn: BillingModelValues.string(json['due_on']),
      periodStart: BillingModelValues.string(json['period_start']),
      periodEnd: BillingModelValues.string(json['period_end']),
      lines: lines,
      creditNotes: notes,
    );
  }
}
