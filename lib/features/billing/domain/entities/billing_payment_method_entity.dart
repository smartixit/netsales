import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';

class BillingPaymentMethodEntity {
  const BillingPaymentMethodEntity({
    required this.paymentMethodId,
    required this.methodKey,
    required this.name,
    required this.methodType,
    required this.requiresProof,
    required this.isActive,
    this.instructions = const [],
    this.currencies = const [],
  });

  final int paymentMethodId;
  final String methodKey;
  final String name;
  final String methodType;
  final bool requiresProof;
  final bool isActive;
  final List<String> instructions;
  final List<BillingCurrencyEntity> currencies;
}
