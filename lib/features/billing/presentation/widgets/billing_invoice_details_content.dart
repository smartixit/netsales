import 'package:flutter/material.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_entity.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_status_badge.dart';
import 'package:netsales/widgets/cards/custom_info_list_tile.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/indicators/custom_interactive_amount_text.dart';

class BillingInvoiceDetailsContent extends StatelessWidget {
  const BillingInvoiceDetailsContent({required this.invoice, super.key});

  final BillingInvoiceEntity invoice;

  @override
  Widget build(BuildContext context) {
    final currencyCode = invoice.currency.code;
    final decimalPlaces = invoice.currency.decimalPlaces;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomSurfaceCard(
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(invoice.invoiceNumber, style: AppTypography.titleLarge),
              const SizedBox(height: 8),
              BillingStatusBadge(
                status: invoice.status,
                serverLabel: invoice.statusLabel,
              ),
              const SizedBox(height: 14),
              _InvoiceDetailFact(
                label: 'تاريخ الإصدار',
                value: invoice.issuedOn ?? '—',
              ),
              _InvoiceDetailFact(
                label: 'تاريخ الاستحقاق',
                value: invoice.dueOn ?? '—',
              ),
              if (invoice.periodStart != null || invoice.periodEnd != null)
                _InvoiceDetailFact(
                  label: 'فترة الفاتورة',
                  value:
                      '${invoice.periodStart ?? '—'} – ${invoice.periodEnd ?? '—'}',
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 16, 4, 8),
          child: Text('ملخص المبالغ', style: AppTypography.titleMedium),
        ),
        CustomSurfaceCard(
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              _InvoiceAmountRow(
                label: 'الإجمالي قبل الخصم والضريبة',
                amount: invoice.subtotal ?? '—',
                currencyCode: currencyCode,
                decimalPlaces: decimalPlaces,
              ),
              _InvoiceAmountRow(
                label: 'الخصم',
                amount: invoice.discount ?? '—',
                currencyCode: currencyCode,
                decimalPlaces: decimalPlaces,
              ),
              _InvoiceAmountRow(
                label: 'الضريبة',
                amount: invoice.tax ?? '—',
                currencyCode: currencyCode,
                decimalPlaces: decimalPlaces,
              ),
              _InvoiceAmountRow(
                label: 'إجمالي الفاتورة',
                amount: invoice.total ?? '—',
                currencyCode: currencyCode,
                decimalPlaces: decimalPlaces,
              ),
              _InvoiceAmountRow(
                label: 'المدفوع المعتمد',
                amount: invoice.paid ?? '—',
                currencyCode: currencyCode,
                decimalPlaces: decimalPlaces,
              ),
              _InvoiceAmountRow(
                label: 'طلبات دفع قيد المراجعة',
                amount: invoice.pendingPayment ?? '—',
                currencyCode: currencyCode,
                decimalPlaces: decimalPlaces,
              ),
              _InvoiceAmountRow(
                label: 'الإشعارات المطبقة',
                amount: invoice.credited ?? '—',
                currencyCode: currencyCode,
                decimalPlaces: decimalPlaces,
              ),
              _InvoiceAmountRow(
                label: 'الرصيد المتبقي',
                amount: invoice.remaining ?? '—',
                currencyCode: currencyCode,
                decimalPlaces: decimalPlaces,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 16, 4, 8),
          child: Text('بنود الفاتورة', style: AppTypography.titleMedium),
        ),
        if (invoice.lines.isEmpty)
          const CustomSurfaceCard(
            margin: EdgeInsets.all(4),
            padding: EdgeInsets.all(14),
            child: Text('لا توجد بنود مسجلة لهذه الفاتورة.'),
          )
        else
          ...invoice.lines.map(
            (line) => CustomSurfaceCard(
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: CustomInfoListTile(
                title: Text(line.description),
                subtitle: Text('${line.lineType} · الكمية ${line.quantity}'),
                trailing: CustomInteractiveAmountText(
                  amount: line.total ?? '—',
                  currencyCode: currencyCode,
                  decimalPlaces: decimalPlaces,
                  enableTooltip: false,
                  trailingText: currencyCode,
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 16, 4, 8),
          child: Text('الإشعارات الدائنة', style: AppTypography.titleMedium),
        ),
        if (invoice.creditNotes.isEmpty)
          const CustomSurfaceCard(
            margin: EdgeInsets.all(4),
            padding: EdgeInsets.all(14),
            child: Text('لا توجد إشعارات دائنة مرتبطة بهذه الفاتورة.'),
          )
        else
          ...invoice.creditNotes.map(
            (note) => CustomSurfaceCard(
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: CustomInfoListTile(
                title: Text(note.creditNoteNumber),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BillingStatusBadge(status: note.status),
                    if (note.issuedAt != null)
                      Text('تاريخ الإصدار: ${note.issuedAt}'),
                    _InvoiceCreditAmount(
                      label: 'المطبق على الذمم',
                      amount: note.appliedToReceivable ?? '—',
                      currencyCode: currencyCode,
                      decimalPlaces: decimalPlaces,
                    ),
                    _InvoiceCreditAmount(
                      label: 'القابل للاسترداد',
                      amount: note.refundable ?? '—',
                      currencyCode: currencyCode,
                      decimalPlaces: decimalPlaces,
                    ),
                    _InvoiceCreditAmount(
                      label: 'المسترد',
                      amount: note.refunded ?? '—',
                      currencyCode: currencyCode,
                      decimalPlaces: decimalPlaces,
                    ),
                  ],
                ),
                trailing: CustomInteractiveAmountText(
                  amount: note.total ?? '—',
                  currencyCode: currencyCode,
                  decimalPlaces: decimalPlaces,
                  enableTooltip: false,
                  trailingText: currencyCode,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _InvoiceCreditAmount extends StatelessWidget {
  const _InvoiceCreditAmount({
    required this.label,
    required this.amount,
    required this.currencyCode,
    required this.decimalPlaces,
  });

  final String label;
  final String amount;
  final String? currencyCode;
  final int decimalPlaces;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: '),
          CustomInteractiveAmountText(
            amount: amount,
            currencyCode: currencyCode,
            decimalPlaces: decimalPlaces,
            enableTooltip: false,
            trailingText: currencyCode,
          ),
        ],
      ),
    );
  }
}

class _InvoiceDetailFact extends StatelessWidget {
  const _InvoiceDetailFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 116,
            child: Text(label, style: AppTypography.bodySmall),
          ),
          Expanded(child: Text(value, style: AppTypography.bodyMedium)),
        ],
      ),
    );
  }
}

class _InvoiceAmountRow extends StatelessWidget {
  const _InvoiceAmountRow({
    required this.label,
    required this.amount,
    required this.currencyCode,
    required this.decimalPlaces,
  });

  final String label;
  final dynamic amount;
  final String? currencyCode;
  final int decimalPlaces;

  @override
  Widget build(BuildContext context) {
    return CustomInfoListTile(
      title: Text(label),
      trailing: CustomInteractiveAmountText(
        amount: amount,
        currencyCode: currencyCode,
        decimalPlaces: decimalPlaces,
        enableTooltip: false,
        trailingText: currencyCode,
      ),
    );
  }
}
