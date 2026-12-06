class OperationalReportExport {
  const OperationalReportExport({
    required this.exportId,
    required this.status,
    this.statusLabel,
    this.recordCount,
    this.artifactSize,
    this.downloadUrl,
    this.failureCode,
    this.reportType,
    this.reportTypeLabel,
    this.expiresAt,
    this.operationMessage,
    this.isDownloaded = false,
  });

  final String exportId;
  final String status;
  final String? statusLabel;
  final int? recordCount;
  final int? artifactSize;
  final String? downloadUrl;
  final String? failureCode;
  final String? reportType;
  final String? reportTypeLabel;
  final DateTime? expiresAt;
  final String? operationMessage;
  final bool isDownloaded;

  bool get isReady => status.toUpperCase() == 'READY';
  bool get isFailed => status.toUpperCase() == 'FAILED';
  bool get isExpired => status.toUpperCase() == 'EXPIRED';
  bool get isPending =>
      status.toUpperCase() == 'QUEUED' || status.toUpperCase() == 'PROCESSING';

  OperationalReportExport copyWith({
    String? status,
    String? statusLabel,
    int? recordCount,
    int? artifactSize,
    String? downloadUrl,
    String? failureCode,
    String? reportType,
    String? reportTypeLabel,
    DateTime? expiresAt,
    String? operationMessage,
    bool? isDownloaded,
  }) {
    return OperationalReportExport(
      exportId: exportId,
      status: status ?? this.status,
      statusLabel: statusLabel ?? this.statusLabel,
      recordCount: recordCount ?? this.recordCount,
      artifactSize: artifactSize ?? this.artifactSize,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      failureCode: failureCode ?? this.failureCode,
      reportType: reportType ?? this.reportType,
      reportTypeLabel: reportTypeLabel ?? this.reportTypeLabel,
      expiresAt: expiresAt ?? this.expiresAt,
      operationMessage: operationMessage ?? this.operationMessage,
      isDownloaded: isDownloaded ?? this.isDownloaded,
    );
  }
}
