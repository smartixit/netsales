import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_status_badge.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/dividers/custom_divider.dart';
import 'package:netsales/widgets/indicators/custom_interactive_amount_text.dart';

class BillingFinancialActivityCard extends StatelessWidget {
  const BillingFinancialActivityCard({
    required this.record,
    required this.referenceKey,
    required this.fallbackTitle,
    required this.amountKey,
    super.key,
  });

  final Map<String, dynamic> record;
  final String referenceKey;
  final String fallbackTitle;
  final String amountKey;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final rawCurrency = record['currency'];
    final currency = rawCurrency is Map
        ? Map<String, dynamic>.from(rawCurrency)
        : const <String, dynamic>{};
    final currencyCode = currency['code']?.toString();
    final decimalPlaces = (currency['decimal_places'] as num?)?.toInt() ?? 2;
    final rawPaymentMethod = record['payment_method'];
    final paymentMethod = rawPaymentMethod is Map
        ? Map<String, dynamic>.from(rawPaymentMethod)
        : const <String, dynamic>{};
    final reference = record[referenceKey]?.toString() ?? fallbackTitle;
    final metadata = <String>[
      if (record['invoice_number'] != null)
        'الفاتورة: \${record['invoice_number']}',
      if (paymentMethod['name'] != null)
        paymentMethod['name'].toString(),
      if (record['external_reference'] != null &&
          record['external_reference'].toString().isNotEmpty)
        'مرجع التحويل: \${record['external_reference']}',
      if (record['reason'] != null && record['reason'].toString().isNotEmpty)
        record['reason'].toString(),
      if (record['received_at'] != null)
        'تاريخ الاستلام: \${record['received_at']}',
      if (record['issued_at'] != null)
        'تاريخ الإصدار: \${record['issued_at']}',
      if (record['processed_at'] != null)
        'تاريخ المعالجة: \${record['processed_at']}',
      if (record['verified_at'] != null)
        'تاريخ الاعتماد: \${record['verified_at']}',
    ];

    return CustomSurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHigh,
                    borderRadius: AppRadius.mdRadius,
                  ),
                  child: Icon(
                    Icons.receipt_outlined,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                AppSpacing.hSm,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reference,
                        style: AppTypography.titleSmall,
                      ),
                      if (metadata.isNotEmpty) ...[
                        AppSpacing.vXs,
                        Text(
                          metadata.join(' · '),
                          style: AppTypography.bodySmall.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                AppSpacing.hSm,
                BillingStatusBadge(
                  status: record['status']?.toString(),
                  serverLabel: record['status_label']?.toString(),
                  compact: true,
                ),
              ],
            ),
          ),
          const CustomDivider(extent: 1),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'المبلغ',
                    style: AppTypography.labelSmall.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                CustomInteractiveAmountText(
                  amount: record[amountKey] ?? '—',
                  currencyCode: currencyCode,
                  decimalPlaces: decimalPlaces,
                  enableTooltip: false,
                  trailingText: currencyCode,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
