/// Typed values accepted by the generic document content model.
///
/// Decimal values are preserved as base-10 strings. They are never converted
/// to floating-point numbers or used for financial calculations. Date/time
/// values retain their typed [DateTime] and an explicit host-formatted label.
sealed class DocumentValue {
  const DocumentValue();
}

final class DocumentTextValue extends DocumentValue {
  const DocumentTextValue(this.value);

  final String value;
}

final class DocumentIntegerValue extends DocumentValue {
  const DocumentIntegerValue(this.value);

  final int value;
}

final class DocumentDecimalValue extends DocumentValue {
  DocumentDecimalValue(String value) : value = _validate(value);

  final String value;

  static String _validate(String value) {
    if (!RegExp(r'^-?(?:0|[1-9][0-9]*)(?:\.[0-9]+)?$').hasMatch(value)) {
      throw ArgumentError.value(
        value,
        'value',
        'Must be a canonical base-10 decimal string without grouping or exponent notation.',
      );
    }
    return value;
  }
}

final class DocumentDateTimeValue extends DocumentValue {
  DocumentDateTimeValue(this.value, {required String displayValue})
    : displayValue = _requireDisplayValue(displayValue);

  final DateTime value;

  /// The user-facing value localized and formatted by the consuming app.
  ///
  /// The renderer never assumes a date order, calendar, time zone, or locale
  /// formatting policy.
  final String displayValue;

  static String _requireDisplayValue(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty || normalized.length > 160) {
      throw ArgumentError.value(
        value,
        'displayValue',
        'Must contain 1-160 characters.',
      );
    }
    return normalized;
  }
}

/// A neutral, locale-independent representation for engine-owned timestamps
/// such as generation and approval metadata. Business dates should use
/// [DocumentDateTimeValue] with an explicit host-formatted display label.
String formatDocumentTimestamp(DateTime value) {
  String twoDigits(int part) => part.toString().padLeft(2, '0');

  final date =
      '${value.year.toString().padLeft(4, '0')}-${twoDigits(value.month)}-${twoDigits(value.day)}';
  final time =
      '${twoDigits(value.hour)}:${twoDigits(value.minute)}:${twoDigits(value.second)}';
  final zone = value.isUtc ? ' UTC' : ' ${value.timeZoneName}';
  return '$date $time$zone';
}

final class DocumentBooleanValue extends DocumentValue {
  const DocumentBooleanValue(this.value);

  final bool value;
}
