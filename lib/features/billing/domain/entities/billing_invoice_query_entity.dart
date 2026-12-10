/// Typed criteria for querying the billing invoice collection.
class BillingInvoiceQueryEntity {
  const BillingInvoiceQueryEntity({
    this.perPage = 25,
    this.cursor,
    this.search,
    this.status,
  }) : assert(perPage > 0);

  final int perPage;
  final String? cursor;
  final String? search;
  final String? status;
}
