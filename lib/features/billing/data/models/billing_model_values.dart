import 'dart:convert';

class BillingModelValues {
  const BillingModelValues._();

  static Map<String, dynamic> map(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map<Object?, Object?>) {
      return Map<String, dynamic>.from(value);
    }
    return const {};
  }

  static List<Map<String, dynamic>> maps(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Map<Object?, Object?>>()
        .map(map)
        .toList(growable: false);
  }

  static List<String> strings(Object? value) {
    if (value is! List<Object?>) return const <String>[];
    return value.map((item) => item.toString()).toList(growable: false);
  }

  static int integer(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static double? decimal(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  static bool boolean(Object? value, {bool fallback = false}) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      return switch (value.toLowerCase()) {
        'true' || '1' || 'yes' => true,
        'false' || '0' || 'no' => false,
        _ => fallback,
      };
    }
    return fallback;
  }

  static String? displayValue(Object? value) {
    if (value == null) return null;
    if (value is Map || value is List) return jsonEncode(value);
    return value.toString();
  }

  static DateTime? dateTime(Object? value) =>
      DateTime.tryParse(value?.toString() ?? '');

  static String? string(Object? value) => value?.toString();

  static String requiredString(Object? value, {String fallback = ''}) =>
      string(value) ?? fallback;
}
