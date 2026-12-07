class BillingCurrencyEntity {
  const BillingCurrencyEntity({
    required this.currencyId,
    required this.code,
    required this.name,
    this.nativeName,
    this.numericCode,
    this.symbol,
    this.decimalPlaces = 2,
    this.isActive = true,
  });

  final int currencyId;
  final String code;
  final String name;
  final String? nativeName;
  final String? numericCode;
  final String? symbol;
  final int decimalPlaces;
  final bool isActive;
}
