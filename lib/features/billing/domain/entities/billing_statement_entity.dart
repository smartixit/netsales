import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';

class BillingStatementBalanceEntity {
  const BillingStatementBalanceEntity({
    required this.currency,
    required this.openingReceivable,
    required this.invoiced,
    required this.verifiedPayments,
    required this.creditsApplied,
    required this.closingReceivable,
    required this.closingCustomerCredit,
    required this.closingRefundableCredit,
  });

  final BillingCurrencyEntity currency;
  final String openingReceivable;
  final String invoiced;
  final String verifiedPayments;
  final String creditsApplied;
  final String closingReceivable;
  final String closingCustomerCredit;
  final String closingRefundableCredit;
}

class BillingStatementEntity {
  const BillingStatementEntity({
    required this.from,
    required this.to,
    required this.balancesByCurrency,
  });

  final String from;
  final String to;
  final List<BillingStatementBalanceEntity> balancesByCurrency;
}
