import 'package:netsales/features/billing/data/models/billing_currency_model.dart';
import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_refund_entity.dart';

class BillingRefundModel extends BillingRefundEntity {
  const BillingRefundModel({
    required super.refundId,
    required super.refundReference,
    required super.paymentId,
    required super.amountMinor,
    required super.amount,
    required super.status,
    required super.currency,
    super.paymentReference,
    super.invoiceId,
    super.invoiceNumber,
    super.creditNoteNumber,
    super.reason,
    super.processedAt,
  });

  factory BillingRefundModel.fromJson(Map<String, dynamic> json) =>
      BillingRefundModel(
        refundId: BillingModelValues.integer(json['refund_id']),
        refundReference: BillingModelValues.requiredString(
          json['refund_reference'],
        ),
        paymentId: BillingModelValues.integer(json['payment_id']),
        amountMinor: BillingModelValues.integer(json['amount_minor']),
        amount: BillingModelValues.requiredString(json['amount'], fallback: '0'),
        status: BillingModelValues.requiredString(json['status']),
        currency: BillingCurrencyModel.fromJson(
          BillingModelValues.map(json['currency']),
        ),
        paymentReference: BillingModelValues.string(json['payment_reference']),
        invoiceId: json['invoice_id'] == null
            ? null
            : BillingModelValues.integer(json['invoice_id']),
        invoiceNumber: BillingModelValues.string(json['invoice_number']),
        creditNoteNumber: BillingModelValues.string(
          json['credit_note_number'],
        ),
        reason: BillingModelValues.string(json['reason']),
        processedAt: BillingModelValues.string(json['processed_at']),
      );
}
