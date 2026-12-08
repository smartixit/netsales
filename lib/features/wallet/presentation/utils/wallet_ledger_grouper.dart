import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/features/wallet/domain/entities/wallet_log_entry.dart';

/// مجموعة حركات دفتر المحفظة التي تنتمي إلى يوم واحد.
class WalletLedgerDayGroup {
  const WalletLedgerDayGroup({
    required this.key,
    required this.label,
    required this.entries,
  });

  /// مفتاح اليوم بصيغة `yyyy-MM-dd` — ثابت وقابل للمقارنة والترتيب.
  final String key;

  /// عنوان العرض الجاهز: «اليوم» / «أمس» / التاريخ الكامل.
  final String label;

  /// حركات اليوم مرتبة كما وردت من الخادم.
  final List<WalletLogEntry> entries;
}

/// يجمّع حركات دفتر المحفظة حسب **اليوم** لا حسب الطابع الزمني الدقيق.
///
/// المنطق مشترك بين محفظة الشبكة ومحفظة نقطة البيع، ويبقى خالصاً من أي
/// اعتماد على Flutter أو GetX ليكون قابلاً للاختبار مباشرة.
class WalletLedgerGrouper {
  WalletLedgerGrouper._();

  /// مفتاح المجموعة الاحتياطية للحركات التي تعذّر تحليل تاريخها.
  static const String undatedKey = '__undated__';

  /// عنوان المجموعة الاحتياطية.
  static const String undatedLabel = 'حركات بدون تاريخ';

  /// يعيد المجموعات مرتبة تنازلياً حسب اليوم، مع تثبيت المجموعة المجهولة أخيراً.
  static List<WalletLedgerDayGroup> group(
    Iterable<WalletLogEntry> logs, {
    DateTime? now,
  }) {
    final buckets = <String, List<WalletLogEntry>>{};
    final labels = <String, String>{};

    for (final log in logs) {
      final date = entryDate(log);
      if (date == null) {
        buckets.putIfAbsent(undatedKey, () => <WalletLogEntry>[]).add(log);
        continue;
      }
      final key = DateFormatter.dayKey(date);
      buckets.putIfAbsent(key, () => <WalletLogEntry>[]).add(log);
      labels.putIfAbsent(key, () => DateFormatter.dayLabel(date, now: now));
    }

    final orderedKeys = buckets.keys
        .where((key) => key != undatedKey)
        .toList()
      // مفاتيح `yyyy-MM-dd` مرتبة نصياً = مرتبة زمنياً.
      ..sort((a, b) => b.compareTo(a));
    if (buckets.containsKey(undatedKey)) orderedKeys.add(undatedKey);

    return [
      for (final key in orderedKeys)
        WalletLedgerDayGroup(
          key: key,
          label: key == undatedKey ? undatedLabel : labels[key]!,
          entries: List<WalletLogEntry>.unmodifiable(buckets[key]!),
        ),
    ];
  }

  /// تاريخ الحركة بالتوقيت المحلي، أو `null` إذا تعذّر تحليله.
  static DateTime? entryDate(WalletLogEntry log) {
    final raw = log.logDate ?? log.createdAt ?? '';
    return DateFormatter.tryParse(raw)?.toLocal();
  }
}
