import 'package:netsales/features/billing/data/models/billing_currency_model.dart';
import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_payment_method_entity.dart';

class BillingPaymentMethodModel extends BillingPaymentMethodEntity {
  const BillingPaymentMethodModel({
    required super.paymentMethodId,
    required super.methodKey,
    required super.name,
    required super.methodType,
    required super.requiresProof,
    required super.isActive,
    super.instructions,
    super.currencies,
  });

  factory BillingPaymentMethodModel.fromJson(Map<String, dynamic> json) {
    final rawInstructions = json['instructions'];
    final instructions = switch (rawInstructions) {
      List<Object?> value => value.map((item) => item.toString()).toList(growable: false),
      Map<Object?, Object?> value => value.values.map((item) => item.toString()).toList(growable: false),
      String value when value.trim().isNotEmpty => [value],
      _ => const <String>[],
    };
    final currencies = BillingModelValues.maps(json['currencies'])
        .map(BillingCurrencyModel.fromJson)
        .toList(growable: false);
    return BillingPaymentMethodModel(
      paymentMethodId: BillingModelValues.integer(json['payment_method_id']),
      methodKey: BillingModelValues.requiredString(json['method_key']),
      name: BillingModelValues.requiredString(json['name']),
      methodType: BillingModelValues.requiredString(json['method_type']),
      requiresProof: BillingModelValues.boolean(json['requires_proof']),
      isActive: BillingModelValues.boolean(json['is_active']),
      instructions: instructions,
      currencies: currencies,
    );
  }
}
