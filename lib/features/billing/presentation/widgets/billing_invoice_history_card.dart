import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_entity.dart';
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

  final BillingInvoiceEntity invoice;
  final bool isMutating;
  final bool hasPaymentMethods;
  final VoidCallback? onDetails;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final invoiceNumber = invoice.invoiceNumber;
    final invoiceId = invoice.invoiceId;
    final currencyCode = invoice.currency.code;
    final decimalPlaces = invoice.currency.decimalPlaces;
    final canPay =
        invoice.canSubmitPayment && (invoice.availableToSubmitMinor ?? 0) > 0;
    final hasSetupDate = invoice.issuedOn != null || invoice.dueOn != null;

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
                        status: invoice.status,
                        serverLabel: invoice.statusLabel,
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
                      amount: invoice.remaining ?? '—',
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
                  if (invoice.issuedOn != null)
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
                          invoice.issuedOn!,
                          textDirection: TextDirection.ltr,
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  if (invoice.dueOn != null)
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
                          invoice.dueOn!,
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
                        amount: invoice.total ?? '—',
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
                    if (invoiceId > 0)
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
