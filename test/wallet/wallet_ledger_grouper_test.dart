import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/enums/wallet_operation_type.dart';
import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/features/wallet/domain/entities/wallet_log_entry.dart';
import 'package:netsales/features/wallet/presentation/utils/wallet_ledger_grouper.dart';

/// سجل دفتر أستاذ مبسّط يكفي لاختبار التجميع اليومي دون أي اعتماد على Flutter.
class _FakeLog implements WalletLogEntry {
  _FakeLog({
    required this.logId,
    this.logDate,
    this.createdAt,
    this.createdByName,
  });

  @override
  final int logId;
  @override
  final String? logDate;
  @override
  final String? createdAt;
  @override
  final String? createdByName;

  @override
  int get walletId => 1;
  @override
  String? get operationTypeLabel => null;
  @override
  String? get operationTypeRaw => 'DEPOSIT';
  @override
  double get amount => 100;
  @override
  double get balanceBefore => 0;
  @override
  double get balanceAfter => 100;
  @override
  String get balanceSnapshotSource => 'wallet';
  @override
  String get currencyCode => 'YER';
  @override
  String get statement => 'إيداع';
  @override
  int? get createdBy => 7;
  @override
  WalletOperationType get typedOperationType =>
      WalletOperationType.fromWire(operationTypeRaw);
  @override
  bool get isDeposit => typedOperationType == WalletOperationType.deposit;
  @override
  bool get isWithdraw => typedOperationType == WalletOperationType.withdraw;
}

void main() {
  group('WalletLedgerGrouper.group', () {
    test('merges every transaction of the same day into one group', () {
      final first = DateTime(2026, 7, 17, 8, 15);
      final second = DateTime(2026, 7, 17, 13, 40);
      final third = DateTime(2026, 7, 17, 23, 59);
      final logs = [
        _FakeLog(logId: 1, logDate: first.toIso8601String()),
        _FakeLog(logId: 2, logDate: second.toIso8601String()),
        _FakeLog(logId: 3, logDate: third.toIso8601String()),
      ];

      final groups = WalletLedgerGrouper.group(logs);

      expect(groups, hasLength(1));
      expect(groups.single.entries, hasLength(3));
      expect(groups.single.key, DateFormatter.dayKey(first));
    });

    test('orders day groups descending regardless of input order', () {
      final logs = [
        _FakeLog(logId: 1, logDate: '2026-07-15T10:00:00Z'),
        _FakeLog(logId: 2, logDate: '2026-07-17T10:00:00Z'),
        _FakeLog(logId: 3, logDate: '2026-07-16T10:00:00Z'),
      ];

      final groups = WalletLedgerGrouper.group(logs);

      expect(groups.map((group) => group.key), [
        DateFormatter.dayKey(DateTime.parse('2026-07-17T10:00:00Z')),
        DateFormatter.dayKey(DateTime.parse('2026-07-16T10:00:00Z')),
        DateFormatter.dayKey(DateTime.parse('2026-07-15T10:00:00Z')),
      ]);
    });

    test('prefers logDate over createdAt when both are present', () {
      final logs = [
        _FakeLog(
          logId: 1,
          logDate: '2026-07-17T10:00:00Z',
          createdAt: '2026-07-01T10:00:00Z',
        ),
      ];

      final groups = WalletLedgerGrouper.group(logs);

      expect(groups, hasLength(1));
      expect(
        groups.single.key,
        DateFormatter.dayKey(DateTime.parse('2026-07-17T10:00:00Z')),
      );
    });

    test('falls back to createdAt when logDate is missing', () {
      final logs = [
        _FakeLog(logId: 1, createdAt: '2026-07-17T10:00:00Z'),
      ];

      final groups = WalletLedgerGrouper.group(logs);

      expect(
        groups.single.key,
        DateFormatter.dayKey(DateTime.parse('2026-07-17T10:00:00Z')),
      );
    });

    test('groups by local day, not by the UTC day of the timestamp', () {
      // منتصف ليل محلي في أي منطقة زمنية موجبة الإزاحة يختلف عن يوم UTC.
      final localMidnight = DateTime(2026, 7, 18, 0, 30);
      final logs = [
        _FakeLog(logId: 1, logDate: localMidnight.toUtc().toIso8601String()),
        _FakeLog(logId: 2, logDate: localMidnight.add(const Duration(minutes: 5)).toUtc().toIso8601String()),
      ];

      final groups = WalletLedgerGrouper.group(logs);

      expect(groups, hasLength(1));
      expect(groups.single.key, DateFormatter.dayKey(localMidnight));
      expect(WalletLedgerGrouper.entryDate(logs.first), isNotNull);
      expect(WalletLedgerGrouper.entryDate(logs.first)!.isUtc, isFalse);
    });

    test('places undated transactions last and labels them clearly', () {
      final logs = [
        _FakeLog(logId: 1),
        _FakeLog(logId: 2, logDate: '2026-07-17T10:00:00Z'),
        _FakeLog(logId: 3, logDate: 'not-a-date'),
      ];

      final groups = WalletLedgerGrouper.group(logs);

      expect(groups, hasLength(2));
      expect(groups.last.key, WalletLedgerGrouper.undatedKey);
      expect(groups.last.label, WalletLedgerGrouper.undatedLabel);
      expect(groups.last.entries.map((log) => log.logId), [1, 3]);
    });

    test('labels today and yesterday when a reference date is supplied', () {
      final now = DateTime(2026, 7, 17, 20);
      final logs = [
        _FakeLog(logId: 1, logDate: DateTime(2026, 7, 17, 9).toIso8601String()),
        _FakeLog(logId: 2, logDate: DateTime(2026, 7, 16, 9).toIso8601String()),
        _FakeLog(logId: 3, logDate: DateTime(2026, 7, 10, 9).toIso8601String()),
      ];

      final groups = WalletLedgerGrouper.group(logs, now: now);

      expect(groups.map((group) => group.label), [
        'اليوم',
        'أمس',
        DateFormatter.fullDate(DateTime(2026, 7, 10, 9)),
      ]);
    });

    test('returns an immutable entry list and an empty result for no logs', () {
      expect(WalletLedgerGrouper.group(const []), isEmpty);

      final groups = WalletLedgerGrouper.group([
        _FakeLog(logId: 1, logDate: '2026-07-17T10:00:00Z'),
      ]);

      expect(
        () => groups.single.entries.add(
          _FakeLog(logId: 2, logDate: '2026-07-17T10:00:00Z'),
        ),
        throwsUnsupportedError,
      );
    });
  });
}
