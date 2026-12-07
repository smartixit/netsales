import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';

class BillingRefundEntity {
  const BillingRefundEntity({
    required this.refundId,
    required this.refundReference,
    required this.paymentId,
    required this.amountMinor,
    required this.amount,
    required this.status,
    required this.currency,
    this.paymentReference,
    this.invoiceId,
    this.invoiceNumber,
    this.creditNoteNumber,
    this.reason,
    this.processedAt,
  });

  final int refundId;
  final String refundReference;
  final int paymentId;
  final int amountMinor;
  final String amount;
  final String status;
  final BillingCurrencyEntity currency;
  final String? paymentReference;
  final int? invoiceId;
  final String? invoiceNumber;
  final String? creditNoteNumber;
  final String? reason;
  final String? processedAt;
}
