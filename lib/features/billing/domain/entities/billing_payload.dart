class BillingPayload {
  const BillingPayload(this.data, {this.message});

  final Map<String, dynamic> data;

  /// The exact success message returned by the billing API.
  final String? message;

  factory BillingPayload.fromJson(
    Map<String, dynamic> json, {
    String? message,
  }) => BillingPayload(
    Map<String, dynamic>.unmodifiable(json),
    message: message,
  );

  Map<String, dynamic> toJson() => data;
}
