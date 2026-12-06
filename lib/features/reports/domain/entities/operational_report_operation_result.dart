/// Carries the original backend operation message alongside its domain result.
class OperationalReportOperationResult<T> {
  const OperationalReportOperationResult({
    required this.data,
    required this.message,
  });

  final T data;
  final String message;
}
