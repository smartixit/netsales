import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_entity.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_dialogs.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/dividers/custom_divider.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/indicators/custom_interactive_amount_text.dart';

class BillingOverviewRecentInvoices extends StatelessWidget {
  const BillingOverviewRecentInvoices({
    required this.controller,
    required this.invoices,
    super.key,
  });

  final BillingController controller;
  final List<BillingInvoiceEntity> invoices;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final recentInvoices = invoices.take(3).toList(growable: false);

    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('آخر الفواتير', style: AppTypography.titleMedium),
                    AppSpacing.vXxs,
                    Text(
                      'أحدث الفواتير المسجلة على حساب الفوترة.',
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              CustomButton.text(
                text: 'عرض الكل',
                suffix: Icons.arrow_forward_rounded,
                onPressed: () => controller.selectWorkspaceTab(2),
              ),
            ],
          ),
          AppSpacing.vMd,
          if (recentInvoices.isEmpty)
            const CustomEmptyState.compact(
              title: 'لا توجد فواتير بعد',
              subtitle: 'ستظهر الفواتير الصادرة هنا.',
            )
          else
            for (var index = 0; index < recentInvoices.length; index++) ...[
              if (index > 0) const CustomDivider(extent: 1),
              BillingOverviewRecentInvoiceTile(
                invoice: recentInvoices[index],
                controller: controller,
              ),
            ],
        ],
      ),
    );
  }
}

class BillingOverviewRecentInvoiceTile extends StatelessWidget {
  const BillingOverviewRecentInvoiceTile({
    required this.invoice,
    required this.controller,
    super.key,
  });

  final BillingInvoiceEntity invoice;
  final BillingController controller;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final id = invoice.invoiceId;
    final code = invoice.currency.code;
    final places = invoice.currency.decimalPlaces;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invoice.invoiceNumber,
                  textDirection: TextDirection.ltr,
                  style: AppTypography.titleSmall,
                ),
                AppSpacing.vXxs,
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xxs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    BillingStatusBadge(
                      status: invoice.status,
                      serverLabel: invoice.statusLabel,
                      compact: true,
                    ),
                    if (invoice.dueOn != null)
                      Text(
                        'الاستحقاق: ${invoice.dueOn}',
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          AppSpacing.hMd,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'المتبقي',
                style: AppTypography.labelSmall.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              AppSpacing.vXxs,
              CustomInteractiveAmountText(
                amount: invoice.remaining ?? '—',
                currencyCode: code,
                decimalPlaces: places,
                enableTooltip: false,
                trailingText: code,
              ),
              if (id > 0)
                CustomButton.text(
                  text: 'التفاصيل',
                  size: AppButtonSize.small,
                  onPressed: () =>
                      BillingDialogs.invoiceDetails(controller, id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
