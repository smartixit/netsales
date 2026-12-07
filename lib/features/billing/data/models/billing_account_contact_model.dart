import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_contact_entity.dart';

class BillingAccountContactModel extends BillingAccountContactEntity {
  const BillingAccountContactModel({
    required super.contactId,
    required super.name,
    super.email,
    super.phone,
    super.isPrimary,
    super.receivesInvoices,
  });

  factory BillingAccountContactModel.fromJson(Map<String, dynamic> json) =>
      BillingAccountContactModel(
        contactId: BillingModelValues.integer(json['contact_id']),
        name: BillingModelValues.requiredString(json['name']),
        email: BillingModelValues.string(json['email']),
        phone: BillingModelValues.string(json['phone']),
        isPrimary: BillingModelValues.boolean(json['is_primary']),
        receivesInvoices: BillingModelValues.boolean(
          json['receives_invoices'],
          fallback: true,
        ),
      );

  Map<String, dynamic> toJson() => {
    'contact_id': contactId,
    'name': name,
    'email': email,
    'phone': phone,
    'is_primary': isPrimary,
    'receives_invoices': receivesInvoices,
  };
}
