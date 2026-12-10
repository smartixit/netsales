/// A transport-independent page of domain records.
class BillingCursorPageEntity<T> {
  const BillingCursorPageEntity({required this.items, this.nextCursor});

  final List<T> items;
  final String? nextCursor;
}
