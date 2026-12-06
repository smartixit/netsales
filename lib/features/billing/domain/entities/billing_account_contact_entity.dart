class BillingAccountContactEntity {
  const BillingAccountContactEntity({
    required this.contactId,
    required this.name,
    this.email,
    this.phone,
    this.isPrimary = false,
    this.receivesInvoices = true,
  });

  final int contactId;
  final String name;
  final String? email;
  final String? phone;
  final bool isPrimary;
  final bool receivesInvoices;
}
