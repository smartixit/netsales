class BillingOperationResult<T> {
  const BillingOperationResult({
    required this.data,
    required this.message,
    this.isIdempotentHit = false,
    this.idempotencyKey,
  });

  final T? data;
  final String message;
  final bool isIdempotentHit;
  final String? idempotencyKey;
}
