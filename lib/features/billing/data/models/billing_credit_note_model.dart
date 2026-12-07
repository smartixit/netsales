import 'package:netsales/features/billing/data/models/billing_currency_model.dart';
import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_credit_note_entity.dart';

class BillingCreditNoteModel extends BillingCreditNoteEntity {
  const BillingCreditNoteModel({
    required super.creditNoteId,
    required super.creditNoteNumber,
    required super.status,
    required super.totalMinor,
    required super.appliedToReceivableMinor,
    required super.refundableMinor,
    required super.refundedMinor,
    super.invoiceId,
    super.invoiceNumber,
    super.reason,
    super.total,
    super.appliedToReceivable,
    super.refundable,
    super.refunded,
    super.issuedAt,
    super.currency,
  });

  factory BillingCreditNoteModel.fromJson(Map<String, dynamic> json) {
    final currency = BillingModelValues.map(json['currency']);
    return BillingCreditNoteModel(
      creditNoteId: BillingModelValues.integer(json['credit_note_id']),
      creditNoteNumber: BillingModelValues.requiredString(
        json['credit_note_number'],
      ),
      status: BillingModelValues.requiredString(json['status']),
      totalMinor: BillingModelValues.integer(json['total_minor']),
      appliedToReceivableMinor: BillingModelValues.integer(
        json['applied_to_receivable_minor'],
      ),
      refundableMinor: BillingModelValues.integer(json['refundable_minor']),
      refundedMinor: BillingModelValues.integer(json['refunded_minor']),
      invoiceId: json['invoice_id'] == null
          ? null
          : BillingModelValues.integer(json['invoice_id']),
      invoiceNumber: BillingModelValues.string(json['invoice_number']),
      reason: BillingModelValues.string(json['reason']),
      total: BillingModelValues.string(json['total']),
      appliedToReceivable: BillingModelValues.string(
        json['applied_to_receivable'],
      ),
      refundable: BillingModelValues.string(json['refundable']),
      refunded: BillingModelValues.string(json['refunded']),
      issuedAt: BillingModelValues.string(json['issued_at']),
      currency: currency.isEmpty
          ? null
          : BillingCurrencyModel.fromJson(currency),
    );
  }
}
