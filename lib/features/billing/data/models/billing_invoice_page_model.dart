import 'package:netsales/features/billing/data/models/billing_invoice_model.dart';
import 'package:netsales/features/billing/domain/entities/billing_cursor_page_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_entity.dart';

/// Parses the Laravel cursor-paginator envelope at the data boundary.
class BillingInvoicePageModel
    extends BillingCursorPageEntity<BillingInvoiceEntity> {
  const BillingInvoicePageModel({required super.items, super.nextCursor});

  factory BillingInvoicePageModel.fromJson(
    Map<String, dynamic> json, {
    String? responseNextCursor,
    Map<String, dynamic>? responseMeta,
  }) {
    final nestedData = json['data'];
    final envelope = nestedData is Map ? _asMap(nestedData) : json;

    final rawRows = envelope['data'] ?? envelope['items'];
    if (rawRows is! List) {
      throw const FormatException(
        'استجابة قائمة الفواتير لا تحتوي على سجلات صالحة.',
      );
    }

    final invoices = rawRows
        .map((row) {
          if (row is! Map) {
            throw const FormatException('سجل الفاتورة غير صالح.');
          }
          return BillingInvoiceModel.fromJson(_asMap(row));
        })
        .toList(growable: false);

    return BillingInvoicePageModel(
      items: invoices,
      nextCursor:
          _nextCursor(envelope) ??
          _responseCursor(responseNextCursor, responseMeta),
    );
  }

  static String? _responseCursor(
    String? responseNextCursor,
    Map<String, dynamic>? responseMeta,
  ) {
    if (responseNextCursor != null && responseNextCursor.isNotEmpty) {
      return responseNextCursor;
    }
    final metaCursor = responseMeta?['next_cursor'];
    return metaCursor is String && metaCursor.isNotEmpty ? metaCursor : null;
  }

  static Map<String, dynamic> _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    throw const FormatException('بنية استجابة الفوترة غير صالحة.');
  }

  static String? _nextCursor(Map<String, dynamic> envelope) {
    final directCursor = envelope['next_cursor'];
    if (directCursor is String && directCursor.isNotEmpty) {
      return directCursor;
    }

    final meta = envelope['meta'];
    if (meta is Map) {
      final metaCursor = meta['next_cursor'];
      if (metaCursor is String && metaCursor.isNotEmpty) {
        return metaCursor;
      }
    }

    Object? next = envelope['next_page_url'];
    final links = envelope['links'];
    if (next == null && links is Map) next = links['next'];
    if (next == null) return null;
    if (next is! String || next.isEmpty) {
      throw const FormatException('رابط الصفحة التالية للفواتير غير صالح.');
    }

    final cursor = Uri.tryParse(next)?.queryParameters['cursor'];
    if (cursor == null || cursor.isEmpty) {
      throw const FormatException(
        'رابط الصفحة التالية لا يحتوي على مؤشر ترقيم صالح.',
      );
    }
    return cursor;
  }
}
