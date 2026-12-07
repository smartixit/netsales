class BillingAccountUpdateEntity {
  const BillingAccountUpdateEntity({
    required this.legalName,
    this.billingEmail,
    this.taxNumber,
    this.billingAddress,
    required this.paymentTermsDays,
  });

  final String legalName;
  final String? billingEmail;
  final String? taxNumber;
  final String? billingAddress;
  final int paymentTermsDays;
}
