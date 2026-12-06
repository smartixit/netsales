import 'package:netsales/features/billing/domain/entities/billing_account_contact_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';

class BillingAccountEntity {
  const BillingAccountEntity({
    required this.billingAccountId,
    required this.networkId,
    required this.accountNumber,
    required this.legalName,
    required this.status,
    required this.defaultCurrency,
    this.networkName,
    this.billingEmail,
    this.taxNumber,
    this.billingAddress,
    this.paymentTermsDays = 0,
    this.contacts = const [],
    this.createdAt,
  });

  final int billingAccountId;
  final int networkId;
  final String accountNumber;
  final String legalName;
  final String status;
  final BillingCurrencyEntity defaultCurrency;
  final String? networkName;
  final String? billingEmail;
  final String? taxNumber;
  final String? billingAddress;
  final int paymentTermsDays;
  final List<BillingAccountContactEntity> contacts;
  final String? createdAt;
}
