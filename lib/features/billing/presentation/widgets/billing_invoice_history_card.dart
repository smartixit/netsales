import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/dividers/custom_divider.dart';
import 'package:netsales/widgets/indicators/custom_interactive_amount_text.dart';

class BillingInvoiceHistoryCard extends StatelessWidget {
  const BillingInvoiceHistoryCard({
    required this.invoice,
    required this.isMutating,
    required this.hasPaymentMethods,
    required this.onDetails,
    required this.onPay,
    super.key,
  });

  final Map<String, dynamic> invoice;
  final bool isMutating;
  final bool hasPaymentMethods;
  final VoidCallback? onDetails;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final invoiceNumber =
        invoice['invoice_number']?.toString() ?? 'فاتورة';
    final invoiceId = (invoice['invoice_id'] as num?)?.toInt();
    final rawCurrency = invoice['currency'];
    final currency = rawCurrency is Map
        ? Map<String, dynamic>.from(rawCurrency)
        : const <String, dynamic>{};
    final currencyCode = currency['code']?.toString();
    final decimalPlaces = (currency['decimal_places'] as num?)?.toInt() ?? 2;
    final availableMinor =
        int.tryParse(invoice['available_to_submit_minor']?.toString() ?? '0') ??
        0;
    final canPay = invoice['can_submit_payment'] == true &&
        availableMinor > 0 &&
        invoiceId != null;
    final hasSetupDate = invoice['issued_on'] != null ||
        invoice['due_on'] != null;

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
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: AppRadius.mdRadius,
                  ),
                  child: Icon(
                    Icons.receipt_long_outlined,
                    size: 19,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                AppSpacing.hMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        invoiceNumber,
                        textDirection: TextDirection.ltr,
                        style: AppTypography.titleSmall,
                      ),
                      AppSpacing.vXs,
                      BillingStatusBadge(
                        status: invoice['status']?.toString(),
                        serverLabel: invoice['status_label']?.toString(),
                        compact: true,
                      ),
                    ],
                  ),
                ),
                AppSpacing.hSm,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'الرصيد المتبقي',
                      style: AppTypography.labelSmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    AppSpacing.vXxs,
                    CustomInteractiveAmountText(
                      amount: invoice['remaining'] ?? '—',
                      currencyCode: currencyCode,
                      decimalPlaces: decimalPlaces,
                      enableTooltip: false,
                      trailingText: currencyCode,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (hasSetupDate) ...[
            const CustomDivider(extent: 1),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Wrap(
                spacing: AppSpacing.xxl,
                runSpacing: AppSpacing.xs,
                children: [
                  if (invoice['issued_on'] != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تاريخ الإصدار',
                          style: AppTypography.labelSmall.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        AppSpacing.vXxs,
                        Text(
                          invoice['issued_on'].toString(),
                          textDirection: TextDirection.ltr,
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  if (invoice['due_on'] != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تاريخ الاستحقاق',
                          style: AppTypography.labelSmall.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        AppSpacing.vXxs,
                        Text(
                          invoice['due_on'].toString(),
                          textDirection: TextDirection.ltr,
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'إجمالي الفاتورة',
                        style: AppTypography.labelSmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      AppSpacing.vXxs,
                      CustomInteractiveAmountText(
                        amount: invoice['total'] ?? '—',
                        currencyCode: currencyCode,
                        decimalPlaces: decimalPlaces,
                        enableTooltip: false,
                        trailingText: currencyCode,
                      ),
                    ],
                  ),
                ),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    if (invoiceId != null)
                      CustomButton.text(
                        text: 'التفاصيل',
                        size: AppButtonSize.small,
                        onPressed: onDetails,
                      ),
                    if (canPay && hasPaymentMethods)
                      CustomButton.primary(
                        text: 'تقديم طلب دفع',
                        size: AppButtonSize.small,
                        loading: isMutating,
                        onPressed: isMutating ? null : onPay,
                      )
                    else if (canPay && !hasPaymentMethods)
                      Text(
                        'لا توجد وسيلة دفع بهذه العملة.',
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
