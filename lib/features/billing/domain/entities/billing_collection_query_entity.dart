/// Typed query criteria shared by billing cursor-backed collections.
class BillingCollectionQueryEntity {
  const BillingCollectionQueryEntity({
    this.perPage = 25,
    this.cursor,
    this.search,
    this.status,
  }) : assert(perPage > 0);

  final int perPage;
  final String? cursor;
  final String? search;
  final String? status;

  BillingCollectionQueryEntity withCursor(String? value) =>
      BillingCollectionQueryEntity(
        perPage: perPage,
        cursor: value,
        search: search,
        status: status,
      );
}
