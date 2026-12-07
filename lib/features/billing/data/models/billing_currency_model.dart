import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';

class BillingCurrencyModel extends BillingCurrencyEntity {
  const BillingCurrencyModel({
    required super.currencyId,
    required super.code,
    required super.name,
    super.nativeName,
    super.numericCode,
    super.symbol,
    super.decimalPlaces,
    super.isActive,
  });

  factory BillingCurrencyModel.fromJson(Map<String, dynamic> json) =>
      BillingCurrencyModel(
        currencyId: BillingModelValues.integer(json['currency_id']),
        code: BillingModelValues.requiredString(json['code']),
        name: BillingModelValues.requiredString(json['name']),
        nativeName: BillingModelValues.string(json['native_name']),
        numericCode: BillingModelValues.string(json['numeric_code']),
        symbol: BillingModelValues.string(json['symbol']),
        decimalPlaces: BillingModelValues.integer(
          json['decimal_places'],
          fallback: 2,
        ),
        isActive: BillingModelValues.boolean(json['is_active'], fallback: true),
      );
}
