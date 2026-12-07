class BillingInvoiceLineEntity {
  const BillingInvoiceLineEntity({
    required this.invoiceLineId,
    required this.description,
    required this.lineType,
    required this.quantity,
    required this.unitAmountMinor,
    required this.subtotalMinor,
    required this.discountMinor,
    required this.taxMinor,
    required this.totalMinor,
    this.unitAmount,
    this.subtotal,
    this.discount,
    this.tax,
    this.total,
  });

  final int invoiceLineId;
  final String description;
  final String lineType;
  final String quantity;
  final int unitAmountMinor;
  final int subtotalMinor;
  final int discountMinor;
  final int taxMinor;
  final int totalMinor;
  final String? unitAmount;
  final String? subtotal;
  final String? discount;
  final String? tax;
  final String? total;
}
