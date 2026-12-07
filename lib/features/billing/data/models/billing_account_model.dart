import 'package:netsales/features/billing/data/models/billing_account_contact_model.dart';
import 'package:netsales/features/billing/data/models/billing_currency_model.dart';
import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_entity.dart';

class BillingAccountModel extends BillingAccountEntity {
  const BillingAccountModel({
    required super.billingAccountId,
    required super.networkId,
    required super.accountNumber,
    required super.legalName,
    required super.status,
    required super.defaultCurrency,
    super.networkName,
    super.billingEmail,
    super.taxNumber,
    super.billingAddress,
    super.paymentTermsDays,
    super.contacts,
    super.createdAt,
  });

  factory BillingAccountModel.fromJson(Map<String, dynamic> json) {
    final contacts = BillingModelValues.maps(json['contacts'])
        .map(BillingAccountContactModel.fromJson)
        .toList(growable: false);
    return BillingAccountModel(
      billingAccountId: BillingModelValues.integer(
        json['billing_account_id'],
      ),
      networkId: BillingModelValues.integer(json['network_id']),
      accountNumber: BillingModelValues.requiredString(json['account_number']),
      legalName: BillingModelValues.requiredString(json['legal_name']),
      status: BillingModelValues.requiredString(json['status']),
      defaultCurrency: BillingCurrencyModel.fromJson(
        BillingModelValues.map(json['default_currency']),
      ),
      networkName: BillingModelValues.string(json['network_name']),
      billingEmail: BillingModelValues.string(json['billing_email']),
      taxNumber: BillingModelValues.string(json['tax_number']),
      billingAddress: BillingModelValues.string(json['billing_address']),
      paymentTermsDays: BillingModelValues.integer(
        json['payment_terms_days'],
      ),
      contacts: contacts,
      createdAt: BillingModelValues.string(json['created_at']),
    );
  }
}
