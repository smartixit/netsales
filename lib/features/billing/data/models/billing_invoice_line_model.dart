import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_line_entity.dart';

class BillingInvoiceLineModel extends BillingInvoiceLineEntity {
  const BillingInvoiceLineModel({
    required super.invoiceLineId,
    required super.description,
    required super.lineType,
    required super.quantity,
    required super.unitAmountMinor,
    required super.subtotalMinor,
    required super.discountMinor,
    required super.taxMinor,
    required super.totalMinor,
    super.unitAmount,
    super.subtotal,
    super.discount,
    super.tax,
    super.total,
  });

  factory BillingInvoiceLineModel.fromJson(Map<String, dynamic> json) =>
      BillingInvoiceLineModel(
        invoiceLineId: BillingModelValues.integer(json['invoice_line_id']),
        description: BillingModelValues.requiredString(json['description']),
        lineType: BillingModelValues.requiredString(json['line_type']),
        quantity: BillingModelValues.requiredString(json['quantity']),
        unitAmountMinor: BillingModelValues.integer(json['unit_amount_minor']),
        subtotalMinor: BillingModelValues.integer(json['subtotal_minor']),
        discountMinor: BillingModelValues.integer(json['discount_minor']),
        taxMinor: BillingModelValues.integer(json['tax_minor']),
        totalMinor: BillingModelValues.integer(json['total_minor']),
        unitAmount: BillingModelValues.string(json['unit_amount']),
        subtotal: BillingModelValues.string(json['subtotal']),
        discount: BillingModelValues.string(json['discount']),
        tax: BillingModelValues.string(json['tax']),
        total: BillingModelValues.string(json['total']),
      );
}
