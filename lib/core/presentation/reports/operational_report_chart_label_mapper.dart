import 'package:netsales/core/enums/invoice_payment_status.dart';
import 'package:netsales/core/enums/receivable_aging_bucket.dart';
import 'package:netsales/core/enums/request_status.dart';
import 'package:netsales/core/enums/wallet_operation_type.dart';
import 'package:netsales/core/presentation/enums/enum_presentation.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';

/// Resolves report chart category keys into the app's shared Arabic enum labels.
abstract final class OperationalReportChartLabelMapper {
  static String resolve({
    required String reportType,
    required String rawValue,
  }) {
    final normalized = rawValue.trim();
    if (normalized.isEmpty) return '—';

    final presentation = switch (reportType) {
      'sales' => EnumPresentationRegistry.resolveInvoicePaymentStatus(
          InvoicePaymentStatus.fromWire(normalized),
        ),
      'network_wallet_statement' || 'pos_wallet_statement' =>
        EnumPresentationRegistry.resolveWalletOperationType(
          WalletOperationType.fromWire(normalized),
        ),
      'requests' => EnumPresentationRegistry.resolveRequestStatus(
          RequestStatus.fromWire(normalized),
        ),
      'debt_aging' => _debtAging(normalized),
      _ => null,
    };

    return presentation?.isKnown == true ? presentation!.label : normalized;
  }

  static EnumPresentation _debtAging(String value) {
    final bucket = ReceivableAgingBucket.fromWire(value);
    if (bucket.isKnown) {
      return EnumPresentationRegistry.resolveReceivableAgingBucket(bucket);
    }
    final status = InvoicePaymentStatus.fromWire(value);
    return EnumPresentationRegistry.resolveInvoicePaymentStatus(status);
  }
}
