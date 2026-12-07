class BillingAccountContactInputEntity {
  const BillingAccountContactInputEntity({
    required this.name,
    this.email,
    this.phone,
    this.isPrimary,
    this.receivesInvoices,
  });

  final String name;
  final String? email;
  final String? phone;
  final bool? isPrimary;
  final bool? receivesInvoices;
}
