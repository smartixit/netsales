import 'package:netsales/features/billing/domain/entities/billing_collection_query_entity.dart';

/// Serializes typed billing query criteria at the HTTP boundary.
class BillingCollectionQueryModel {
  const BillingCollectionQueryModel({
    required this.perPage,
    this.cursor,
    this.search,
    this.status,
  });

  factory BillingCollectionQueryModel.fromEntity(
    BillingCollectionQueryEntity query,
  ) => BillingCollectionQueryModel(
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
