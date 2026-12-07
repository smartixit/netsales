import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';

class BillingCreditNoteEntity {
  const BillingCreditNoteEntity({
    required this.creditNoteId,
    required this.creditNoteNumber,
    required this.status,
    required this.totalMinor,
    required this.appliedToReceivableMinor,
    required this.refundableMinor,
    required this.refundedMinor,
    this.invoiceId,
    this.invoiceNumber,
    this.reason,
    this.total,
    this.appliedToReceivable,
    this.refundable,
    this.refunded,
    this.issuedAt,
    this.currency,
  });

  final int creditNoteId;
  final String creditNoteNumber;
  final String status;
  final int totalMinor;
  final int appliedToReceivableMinor;
  final int refundableMinor;
  final int refundedMinor;
  final int? invoiceId;
  final String? invoiceNumber;
  final String? reason;
  final String? total;
  final String? appliedToReceivable;
  final String? refundable;
  final String? refunded;
  final String? issuedAt;
  final BillingCurrencyEntity? currency;
}
