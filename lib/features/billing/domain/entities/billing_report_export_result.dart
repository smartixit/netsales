class BillingReportExportResult {
  const BillingReportExportResult({
    required this.isSuccess,
    this.errorMessage,
  });

  final bool isSuccess;
  final String? errorMessage;
}
