class BillingCursorPage<T> {
  const BillingCursorPage({
    required this.items,
    this.nextCursor,
    this.previousCursor,
  });

  final List<T> items;
  final String? nextCursor;
  final String? previousCursor;
}
