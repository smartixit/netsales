/// Converts a user-entered decimal amount to the currency's minor unit
/// without passing through binary floating-point arithmetic.
abstract final class BillingAmountParser {
  static int? toMinor(String input, int decimalPlaces) {
    if (decimalPlaces < 0 || decimalPlaces > 9) return null;

    final normalizedInput = input
        .trim()
        .replaceAll('٫', '.')
        .replaceAll('٬', ',')
        .replaceAllMapped(RegExp('[٠-٩۰-۹]'), (match) {
          final digit = match.group(0)!.runes.single;
          final zero = digit >= 0x06F0 ? 0x06F0 : 0x0660;
          return (digit - zero).toString();
        });
    final validAmount = RegExp(
      r'^(?:\d+|\d{1,3}(?:,\d{3})+)(?:\.\d*)?

    final parts = value.split('.');
    final wholePart = parts.first;
    final fractionalPart = parts.length == 2 ? parts[1] : '';
    if (fractionalPart.length > decimalPlaces) return null;
    if (decimalPlaces == 0 && fractionalPart.isNotEmpty) return null;

    final scale = BigInt.from(10).pow(decimalPlaces);
    final whole = BigInt.tryParse(wholePart);
    final fractional = BigInt.tryParse(
      fractionalPart.padRight(decimalPlaces, '0').isEmpty
          ? '0'
          : fractionalPart.padRight(decimalPlaces, '0'),
    );
    if (whole == null || fractional == null) return null;

    final amountMinor = whole * scale + fractional;
    const maximumSafeMinor = 0x7fffffffffffffff;
    if (amountMinor <= BigInt.zero ||
        amountMinor > BigInt.from(maximumSafeMinor)) {
      return null;
    }

    return amountMinor.toInt();
  }
}
,
    );
    if (normalizedInput.isEmpty || !validAmount.hasMatch(normalizedInput)) {
      return null;
    }
    final value = normalizedInput.replaceAll(',', '');

    final parts = value.split('.');
    final wholePart = parts.first;
    final fractionalPart = parts.length == 2 ? parts[1] : '';
    if (fractionalPart.length > decimalPlaces) return null;
    if (decimalPlaces == 0 && fractionalPart.isNotEmpty) return null;

    final scale = BigInt.from(10).pow(decimalPlaces);
    final whole = BigInt.tryParse(wholePart);
    final fractional = BigInt.tryParse(
      fractionalPart.padRight(decimalPlaces, '0').isEmpty
          ? '0'
          : fractionalPart.padRight(decimalPlaces, '0'),
    );
    if (whole == null || fractional == null) return null;

    final amountMinor = whole * scale + fractional;
    const maximumSafeMinor = 0x7fffffffffffffff;
    if (amountMinor <= BigInt.zero ||
        amountMinor > BigInt.from(maximumSafeMinor)) {
      return null;
    }

    return amountMinor.toInt();
  }
}
