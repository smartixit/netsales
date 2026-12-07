import 'package:netsales/features/billing/data/models/billing_currency_model.dart';
import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_statement_entity.dart';

class BillingStatementBalanceModel extends BillingStatementBalanceEntity {
  const BillingStatementBalanceModel({
    required super.currency,
    required super.openingReceivable,
    required super.invoiced,
    required super.verifiedPayments,
    required super.creditsApplied,
    required super.closingReceivable,
    required super.closingCustomerCredit,
    required super.closingRefundableCredit,
  });

  factory BillingStatementBalanceModel.fromJson(Map<String, dynamic> json) =>
      BillingStatementBalanceModel(
        currency: BillingCurrencyModel.fromJson(
          BillingModelValues.map(json['currency']),
        ),
        openingReceivable: BillingModelValues.requiredString(
          json['opening_receivable'],
          fallback: '0',
        ),
        invoiced: BillingModelValues.requiredString(
          json['invoiced'],
          fallback: '0',
        ),
        verifiedPayments: BillingModelValues.requiredString(
          json['verified_payments'],
          fallback: '0',
        ),
        creditsApplied: BillingModelValues.requiredString(
          json['credits_applied'],
          fallback: '0',
        ),
        closingReceivable: BillingModelValues.requiredString(
          json['closing_receivable'],
          fallback: '0',
        ),
        closingCustomerCredit: BillingModelValues.requiredString(
          json['closing_customer_credit'],
          fallback: '0',
        ),
        closingRefundableCredit: BillingModelValues.requiredString(
          json['closing_refundable_credit'],
          fallback: '0',
        ),
      );
}

class BillingStatementModel extends BillingStatementEntity {
  const BillingStatementModel({
    required super.from,
    required super.to,
    required super.balancesByCurrency,
  });

  factory BillingStatementModel.fromJson(Map<String, dynamic> json) {
    final period = BillingModelValues.map(json['period']);
    return BillingStatementModel(
      from: BillingModelValues.requiredString(period['from']),
      to: BillingModelValues.requiredString(period['to']),
      balancesByCurrency: BillingModelValues.maps(
        json['balances_by_currency'],
      ).map(BillingStatementBalanceModel.fromJson).toList(growable: false),
    );
  }
}
