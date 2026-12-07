import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/dividers/custom_divider.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/indicators/custom_interactive_amount_text.dart';

class BillingOverviewDueInvoiceCard extends StatelessWidget {
  const BillingOverviewDueInvoiceCard({
    required this.invoice,
    required this.currencyCode,
    required this.decimalPlaces,
    required this.canSubmitPayment,
    required this.hasPendingPayment,
    required this.hasPaymentMethods,
    required this.isMutating,
    required this.onDetails,
    required this.onPay,
    super.key,
  });

  final Map<String, dynamic>? invoice;
  final String currencyCode;
  final int decimalPlaces;
  final bool canSubmitPayment;
  final bool hasPendingPayment;
  final bool hasPaymentMethods;
  final bool isMutating;
  final VoidCallback? onDetails;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final currentInvoice = invoice;

    if (currentInvoice == null) {
      return CustomSurfaceCard(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            Text('الفاتورة المستحقة'),
            CustomEmptyState.compact(
              title: 'لا توجد ذمم مفتوحة',
              subtitle: 'لا توجد فاتورة مستحقة على حساب الفوترة حالياً.',
            ),
          ],
        ),
      );
    }

    final invoiceNumber =
        currentInvoice['invoice_number']?.toString() ?? 'فاتورة';
    final dueOn = currentInvoice['due_on']?.toString();
    final remaining = currentInvoice['remaining'] ?? '—';
    final paid = currentInvoice['paid'] ?? '—';
    final pendingPayment = currentInvoice['pending_payment'] ?? '—';
    final availableToSubmit = currentInvoice['available_to_submit'];
    final hasAvailableToSubmit = availableToSubmit != null &&
        availableToSubmit.toString().trim().isNotEmpty;

    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الفاتورة المستحقة', style: AppTypography.titleMedium),
                    AppSpacing.vXxs,
                    Text(
                      invoiceNumber,
                      textDirection: TextDirection.ltr,
                      style: AppTypography.caption.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              BillingStatusBadge(
                status: currentInvoice['status']?.toString(),
                serverLabel: currentInvoice['status_label']?.toString(),
                compact: true,
              ),
            ],
          ),
          AppSpacing.vMd,
          CustomInteractiveAmountText(
            amount: remaining,
            currencyCode: currencyCode,
            decimalPlaces: decimalPlaces,
            enableTooltip: false,
            trailingText: currencyCode,
          ),
          if (dueOn != null && dueOn.isNotEmpty) ...[
            AppSpacing.vXxs,
            Row(
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  size: 15,
                  color: colors.onSurfaceVariant,
                ),
                AppSpacing.hXs,
                Text(
                  'موعد الاستحقاق: $dueOn',
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
          AppSpacing.vMd,
          const CustomDivider(extent: 1),
          AppSpacing.vSm,
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المدفوع المعتمد',
                      style: AppTypography.labelSmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    AppSpacing.vXxs,
                    CustomInteractiveAmountText(
                      amount: paid,
                      currencyCode: currencyCode,
                      decimalPlaces: decimalPlaces,
                      enableTooltip: false,
                      trailingText: currencyCode,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'طلبات قيد المراجعة',
                      style: AppTypography.labelSmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    AppSpacing.vXxs,
                    CustomInteractiveAmountText(
                      amount: pendingPayment,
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
          AppSpacing.vMd,
          Container(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'المتاح لطلب دفع جديد',
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                if (hasAvailableToSubmit)
                  CustomInteractiveAmountText(
                    amount: availableToSubmit,
                    currencyCode: currencyCode,
                    decimalPlaces: decimalPlaces,
                    enableTooltip: false,
                    trailingText: currencyCode,
                  )
                else
                  Text(
                    'غير متاح',
                    style: AppTypography.labelMedium.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          AppSpacing.vMd,
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              CustomButton.text(
                text: 'التفاصيل',
                foregroundColor: colors.primary,
                onPressed: onDetails,
              ),
              if (canSubmitPayment && hasPaymentMethods)
                CustomButton.primary(
                  text: 'تسجيل دفعة',
                  prefix: Icons.add_card_outlined,
                  loading: isMutating,
                  onPressed: isMutating ? null : onPay,
                )
              else if (canSubmitPayment)
                Text(
                  'لا توجد وسيلة دفع متاحة بهذه العملة.',
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                )
              else if (hasPendingPayment)
                Text(
                  'يوجد طلب دفع بانتظار مراجعة المنصة.',
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.warning,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
