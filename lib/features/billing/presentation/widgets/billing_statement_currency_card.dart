import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_breakpoints.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_statement_amount_metric.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/dividers/custom_divider.dart';
import 'package:netsales/widgets/indicators/custom_interactive_amount_text.dart';

class BillingStatementCurrencyCard extends StatelessWidget {
  const BillingStatementCurrencyCard({
    required this.balance,
    super.key,
  });

  final Map<String, dynamic> balance;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final rawCurrency = balance['currency'];
    final currency = rawCurrency is Map
        ? Map<String, dynamic>.from(rawCurrency)
        : const <String, dynamic>{};
    final currencyName = currency['name']?.toString() ?? 'العملة';
    final currencyCode = currency['code']?.toString() ?? '—';
    final decimalPlaces = (currency['decimal_places'] as num?)?.toInt() ?? 2;
    final columns = AppBreakpoints.columnsFor(context).clamp(2, 4).toInt();

    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: AppRadius.mdRadius,
                ),
                child: Icon(
                  Icons.currency_exchange_rounded,
                  size: 18,
                  color: colors.onPrimaryContainer,
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(currencyName, style: AppTypography.titleSmall),
                    AppSpacing.vXxs,
                    Text(
                      currencyCode,
                      textDirection: TextDirection.ltr,
                      style: AppTypography.caption.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.vMd,
          Container(
            padding: EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.45),
              borderRadius: AppRadius.mdRadius,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الذمم المستحقة الختامية',
                        style: AppTypography.labelSmall.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      AppSpacing.vXxs,
                      CustomInteractiveAmountText(
                        amount: balance['closing_receivable'] ?? '—',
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
          ),
          AppSpacing.vMd,
          const CustomDivider(extent: 1),
          AppSpacing.vMd,
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: AppSpacing.lg,
              mainAxisSpacing: AppSpacing.lg,
              mainAxisExtent: 64,
            ),
            children: [
              BillingStatementAmountMetric(
                label: 'الذمم الافتتاحية',
                amount: balance['opening_receivable'],
                currencyCode: currencyCode,
                decimalPlaces: decimalPlaces,
              ),
              BillingStatementAmountMetric(
                label: 'الفواتير الصادرة',
                amount: balance['invoiced'],
                currencyCode: currencyCode,
                decimalPlaces: decimalPlaces,
              ),
              BillingStatementAmountMetric(
                label: 'المدفوعات المعتمدة',
                amount: balance['verified_payments'],
                currencyCode: currencyCode,
                decimalPlaces: decimalPlaces,
              ),
              BillingStatementAmountMetric(
                label: 'الإشعارات المطبقة',
                amount: balance['credits_applied'],
                currencyCode: currencyCode,
                decimalPlaces: decimalPlaces,
              ),
              BillingStatementAmountMetric(
                label: 'رصيد العميل الدائن',
                amount: balance['closing_customer_credit'],
                currencyCode: currencyCode,
                decimalPlaces: decimalPlaces,
              ),
              BillingStatementAmountMetric(
                label: 'الرصيد القابل للاسترداد',
                amount: balance['closing_refundable_credit'],
                currencyCode: currencyCode,
                decimalPlaces: decimalPlaces,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
