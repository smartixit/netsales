import 'package:netsales/features/billing/data/models/billing_currency_model.dart';
import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/data/models/billing_payment_method_model.dart';
import 'package:netsales/features/billing/domain/entities/billing_payment_entity.dart';

class BillingPaymentModel extends BillingPaymentEntity {
  const BillingPaymentModel({
    required super.paymentId,
    required super.paymentReference,
    required super.invoiceId,
    required super.billingAccountId,
    required super.amountMinor,
    required super.amount,
    required super.status,
    required super.currency,
    super.invoiceNumber,
    super.statusLabel,
    super.paymentMethod,
    super.externalReference,
    super.receivedAt,
    super.verifiedAt,
    super.reviewNote,
  });

  factory BillingPaymentModel.fromJson(Map<String, dynamic> json) {
    final method = BillingModelValues.map(json['payment_method']);
    final currency = BillingModelValues.map(json['currency']);
    return BillingPaymentModel(
      paymentId: BillingModelValues.integer(json['payment_id']),
      paymentReference: BillingModelValues.requiredString(
        json['payment_reference'],
      ),
      invoiceId: BillingModelValues.integer(json['invoice_id']),
      billingAccountId: BillingModelValues.integer(
        json['billing_account_id'],
      ),
      amountMinor: BillingModelValues.integer(json['amount_minor']),
      amount: BillingModelValues.requiredString(
        json['amount'],
        fallback: '0',
      ),
      status: BillingModelValues.requiredString(json['status']),
      currency: BillingCurrencyModel.fromJson(currency),
      invoiceNumber: BillingModelValues.string(json['invoice_number']),
      statusLabel: BillingModelValues.string(json['status_label']),
      paymentMethod: method.isEmpty
          ? null
          : BillingPaymentMethodModel.fromJson(method),
      externalReference: BillingModelValues.string(
        json['external_reference'],
      ),
      receivedAt: BillingModelValues.string(json['received_at']),
      verifiedAt: BillingModelValues.string(json['verified_at']),
      reviewNote: BillingModelValues.string(json['review_note']),
    );
  }
}
