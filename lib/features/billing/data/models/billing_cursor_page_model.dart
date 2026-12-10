import 'package:netsales/features/billing/domain/entities/billing_cursor_page_entity.dart';

/// Maps Laravel cursor-paginator envelopes into typed domain pages.
class BillingCursorPageModel<T> extends BillingCursorPageEntity<T> {
  const BillingCursorPageModel({required super.items, super.nextCursor});

  factory BillingCursorPageModel.fromJson(
    Map<String, dynamic> json, {
    required T Function(Map<String, dynamic>) mapItem,
    String? responseNextCursor,
    Map<String, dynamic>? responseMeta,
  }) {
    final nested = json['data'];
    final envelope = nested is Map ? _asMap(nested) : json;
    final rawRows =
        envelope['data'] ??
        envelope['items'] ??
        (nested is List ? nested : null);
    if (rawRows is! List) {
      throw const FormatException(
        'استجابة قائمة الفوترة لا تحتوي على سجلات صالحة.',
      );
    }

    final items = rawRows
        .map((row) {
          if (row is! Map) {
            throw const FormatException('سجل الفوترة غير صالح.');
          }
          return mapItem(_asMap(row));
        })
        .toList(growable: false);

    return BillingCursorPageModel<T>(
      items: items,
      nextCursor:
          _nextCursor(envelope) ??
          _responseCursor(responseNextCursor, responseMeta),
    );
  }

  static Map<String, dynamic> _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    throw const FormatException('بنية استجابة الفوترة غير صالحة.');
  }

  static String? _responseCursor(String? cursor, Map<String, dynamic>? meta) {
    if (cursor != null && cursor.isNotEmpty) return cursor;
    final value = meta?['next_cursor'];
    return value is String && value.isNotEmpty ? value : null;
  }

  static String? _nextCursor(Map<String, dynamic> envelope) {
    final direct = envelope['next_cursor'];
    if (direct is String && direct.isNotEmpty) return direct;
    final meta = envelope['meta'];
    if (meta is Map) {
      final value = meta['next_cursor'];
      if (value is String && value.isNotEmpty) return value;
    }

    Object? next = envelope['next_page_url'];
    final links = envelope['links'];
    if (next == null && links is Map) next = links['next'];
    if (next == null) return null;
    if (next is! String || next.isEmpty) {
      throw const FormatException('رابط الصفحة التالية للفوترة غير صالح.');
    }
    final cursor = Uri.tryParse(next)?.queryParameters['cursor'];
    if (cursor == null || cursor.isEmpty) {
      throw const FormatException(
        'رابط الصفحة التالية لا يحتوي على مؤشر صالح.',
      );
    }
    return cursor;
  }
}
