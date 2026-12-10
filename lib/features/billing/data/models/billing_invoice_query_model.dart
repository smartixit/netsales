import 'package:netsales/features/billing/domain/entities/billing_invoice_query_entity.dart';

/// Serializes the domain invoice query at the data/HTTP boundary.
class BillingInvoiceQueryModel {
  const BillingInvoiceQueryModel({
    required this.perPage,
    this.cursor,
    this.search,
    this.status,
  });

  factory BillingInvoiceQueryModel.fromEntity(
    BillingInvoiceQueryEntity query,
  ) => BillingInvoiceQueryModel(
    perPage: query.perPage,
    cursor: query.cursor,
    search: query.search,
    status: query.status,
  );

  final int perPage;
  final String? cursor;
  final String? search;
  final String? status;

  Map<String, dynamic> toQueryParameters() => {
    'per_page': perPage,
    if (cursor != null && cursor!.isNotEmpty) 'cursor': cursor,
    if (search != null && search!.trim().isNotEmpty) 'search': search!.trim(),
    if (status != null && status!.isNotEmpty) 'status': status,
  };
}
