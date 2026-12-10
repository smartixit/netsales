import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payment_method_entity.dart';

class BillingPaymentEntity {
  const BillingPaymentEntity({
    required this.paymentId,
    required this.paymentReference,
    required this.invoiceId,
    required this.billingAccountId,
    required this.amountMinor,
    required this.amount,
    required this.status,
    required this.currency,
    this.invoiceNumber,
    this.statusLabel,
    this.paymentMethod,
    this.externalReference,
    this.receivedAt,
    this.verifiedAt,
    this.reviewNote,
  });

  final int paymentId;
  final String paymentReference;
  final int invoiceId;
  final int billingAccountId;
  final int amountMinor;
  final String amount;
  final String status;
  final BillingCurrencyEntity currency;
  final String? invoiceNumber;
  final String? statusLabel;
  final BillingPaymentMethodEntity? paymentMethod;
  final String? externalReference;
  final String? receivedAt;
  final String? verifiedAt;
  final String? reviewNote;
}
