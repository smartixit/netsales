class OperationalReportFileSaveResult {
  const OperationalReportFileSaveResult({
    required this.isSuccess,
    this.errorMessage,
  });

  final bool isSuccess;
  final String? errorMessage;
}
