import 'package:flutter/material.dart';
import 'package:netsales/core/enums/invoice_payment_status.dart';
import 'package:netsales/core/enums/receivable_aging_bucket.dart';
import 'package:netsales/core/enums/request_status.dart';
import 'package:netsales/core/enums/sale_type.dart';
import 'package:netsales/core/enums/wallet_operation_type.dart';
import 'package:netsales/core/presentation/enums/enum_presentation.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_record.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';

class OperationalReportRecordCardViewModel {
  const OperationalReportRecordCardViewModel({
    required this.reference,
    required this.party,
    required this.date,
    required this.amount,
    required this.status,
    required this.detail,
    required this.statusPresentation,
  });

  final String reference;
  final String party;
  final String date;
  final String amount;
  final String status;
  final String detail;
  final EnumPresentation statusPresentation;
}

/// Converts raw, server-defined report fields into presentation-ready card data.
abstract final class OperationalReportRecordCardMapper {
  static OperationalReportRecordCardViewModel map({
    required OperationalReportRecord record,
    required OperationalReportType type,
    required String currencyCode,
  }) {
    final descriptor = switch (type) {
      OperationalReportType.sales => (
        reference: _first(record, ['invoice_uuid', 'invoice_id']),
        party: _first(record, ['pos_name', 'created_by_name']),
        date: _date(record, 'invoice_date'),
        amount: _amount(record, 'invoice_total_amount', currencyCode),
        status: _first(record, ['payment_status']),
        detail:
            'المسدّد: ${_amount(record, 'paid_amount', currencyCode)}  •  المتبقي: ${_amount(record, 'remaining_amount', currencyCode)}',
      ),
      OperationalReportType.expenses => (
        reference: _first(record, ['expense_uuid', 'expense_id']),
        party: _first(
          record,
          ['created_by_name'],
          fallback: 'مصروف الشبكة',
        ),
        date: _date(record, 'expense_date'),
        amount: _amount(record, 'expense_total_amount', currencyCode),
        status: 'مصروف تشغيلي',
        detail: _first(record, ['items'], fallback: 'سند مصروف الشبكة'),
      ),
      OperationalReportType.networkWallet => (
        reference: _first(record, ['log_id']),
        party: _first(record, ['wallet_uuid', 'log_statement']),
        date: _date(record, 'log_date'),
        amount: _amount(record, 'log_amount', currencyCode),
        status: _first(record, ['log_operation']),
        detail: _first(
          record,
          ['created_by_name'],
          fallback: 'حركة محفظة الشبكة',
        ),
      ),
      OperationalReportType.posWallet => (
        reference: _first(record, ['log_id']),
        party: _first(record, ['pos_name', 'wallet_uuid', 'log_statement']),
        date: _date(record, 'log_date'),
        amount: _amount(record, 'log_amount', currencyCode),
        status: _first(record, ['log_operation_type']),
        detail: _first(
          record,
          ['log_statement'],
          fallback: 'حركة محفظة نقطة البيع',
        ),
      ),
      OperationalReportType.debtAging => (
        reference: _first(record, ['invoice_uuid', 'invoice_id']),
        party: _first(record, ['pos_name', 'pos_id']),
        date: _date(record, 'invoice_date'),
        amount: _amount(record, 'remaining_amount', currencyCode),
        status: _first(record, ['aging_bucket', 'payment_status']),
        detail:
            'إجمالي الفاتورة: ${_amount(record, 'invoice_total_amount', currencyCode)}  •  عمر الدين: ${_first(record, ['age_days'])} يوم',
      ),
      OperationalReportType.requests => (
        reference: _first(record, ['request_uuid', 'request_id']),
        party: _first(record, ['pos_name', 'pos_id']),
        date: _date(record, 'request_date'),
        amount: _amount(record, 'request_total_amount', currencyCode),
        status: _first(record, ['status']),
        detail: _saleTypeLabel(_first(record, ['sale_type'])),
      ),
      _ => (
        reference: _first(record, ['reference', 'uuid', 'id', 'log_id']),
        party: _first(
          record,
          ['name', 'pos_name', 'network_name', 'created_by_name'],
        ),
        date: _dateFirst(record, [
          'date',
          'created_at',
          'log_date',
          'invoice_date',
          'request_date',
        ]),
        amount: _amount(record, 'amount', currencyCode),
        status: _first(record, [
          'status',
          'payment_status',
          'log_operation',
          'log_operation_type',
        ]),
        detail: _first(record, ['description', 'statement', 'log_statement']),
      ),
    };

    return OperationalReportRecordCardViewModel(
      reference: descriptor.reference,
      party: descriptor.party,
      date: descriptor.date,
      amount: descriptor.amount,
      status: descriptor.status,
      detail: descriptor.detail,
      statusPresentation: _statusPresentation(type, descriptor.status),
    );
  }

  static String _first(
    OperationalReportRecord record,
    List<String> keys, {
    String fallback = '—',
  }) {
    for (final key in keys) {
      final value = record.textAt(key, fallback: '');
      if (value.isNotEmpty) return value;
    }
    return fallback;
  }

  static String _date(OperationalReportRecord record, String key) =>
      _dateFirst(record, [key]);

  static String _dateFirst(
    OperationalReportRecord record,
    List<String> keys,
  ) {
    for (final key in keys) {
      final raw = record.valueAt(key);
      if (raw == null) continue;
      final parsed = DateTime.tryParse(raw.toString());
      return parsed == null ? raw.toString() : DateFormatter.date(parsed);
    }
    return '—';
  }

  static String _amount(
    OperationalReportRecord record,
    String key,
    String currencyCode,
  ) {
    final raw = record.valueAt(key);
    if (raw == null) return '—';
    final rowCurrency = record.textAt('currency_code', fallback: '');
    final validRowCurrency =
        RegExp(r'^[A-Z]{3}$').hasMatch(rowCurrency.trim());
    final validSummaryCurrency =
        RegExp(r'^[A-Z]{3}$').hasMatch(currencyCode.trim());
    final effectiveCurrency = validRowCurrency
        ? rowCurrency.trim()
        : validSummaryCurrency
            ? currencyCode.trim()
            : '';
    if (effectiveCurrency.isEmpty) return 'غير متاح';
    final formatted = AmountFormatter.format(raw.toString());
    return '$formatted $effectiveCurrency';
  }

  static String _saleTypeLabel(String value) {
    final presentation = EnumPresentationRegistry.resolveSaleType(
      SaleType.fromWire(value),
    );
    return presentation.isKnown ? presentation.label : value;
  }

  static EnumPresentation _statusPresentation(
    OperationalReportType type,
    String value,
  ) {
    final normalized = value.trim();
    if (normalized.isEmpty || normalized == '—') {
      return EnumPresentation.unknown(fallbackLabel: 'غير متاح');
    }

    final presentation = switch (type) {
      OperationalReportType.sales =>
        EnumPresentationRegistry.resolveInvoicePaymentStatus(
          InvoicePaymentStatus.fromWire(normalized),
        ),
      OperationalReportType.networkWallet || OperationalReportType.posWallet =>
        EnumPresentationRegistry.resolveWalletOperationType(
          WalletOperationType.fromWire(normalized),
        ),
      OperationalReportType.requests =>
        EnumPresentationRegistry.resolveRequestStatus(
          RequestStatus.fromWire(normalized),
        ),
      OperationalReportType.debtAging =>
        _debtAgingPresentation(normalized),
      OperationalReportType.expenses => EnumPresentation(
        label: normalized,
        tone: SemanticTone.neutral,
        icon: Icons.receipt_long_outlined,
      ),
      _ => EnumPresentation.unknown(rawValue: normalized),
    };

    return presentation.isKnown
        ? presentation
        : EnumPresentation.unknown(rawValue: normalized);
  }

  static EnumPresentation _debtAgingPresentation(String value) {
    final bucket = ReceivableAgingBucket.fromWire(value);
    if (bucket.isKnown) {
      return EnumPresentationRegistry.resolveReceivableAgingBucket(bucket);
    }
    final paymentStatus = InvoicePaymentStatus.fromWire(value);
    final presentation = EnumPresentationRegistry.resolveInvoicePaymentStatus(
      paymentStatus,
    );
    return presentation.isKnown
        ? presentation
        : EnumPresentation.unknown(rawValue: value);
  }
}
