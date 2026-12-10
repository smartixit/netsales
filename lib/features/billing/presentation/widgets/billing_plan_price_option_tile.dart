import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_price_entity.dart';
import 'package:netsales/features/billing/presentation/formatters/billing_plan_interval_formatter.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/indicators/custom_interactive_amount_text.dart';

class BillingPlanPriceOptionTile extends StatelessWidget {
  const BillingPlanPriceOptionTile({
    required this.price,
    required this.isMutating,
    required this.onSelect,
    super.key,
  });

  final BillingPlanPriceEntity price;
  final bool isMutating;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final hasSetupFee = price.setupFeeMinor > 0;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  BillingPlanIntervalFormatter.format(price),
                  style: AppTypography.titleSmall,
                ),
                AppSpacing.vXxs,
                CustomInteractiveAmountText(
                  amount: price.unitAmount,
                  currencyCode: price.currency.code,
                  decimalPlaces: price.currency.decimalPlaces,
                  trailingText: price.currency.code,
                  enableTooltip: false,
                ),
                if (hasSetupFee) ...[
                  AppSpacing.vXxs,
                  Text(
                    'رسوم التأسيس',
                    style: AppTypography.labelSmall.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  CustomInteractiveAmountText(
                    amount: price.setupFee ?? '0',
                    currencyCode: price.currency.code,
                    decimalPlaces: price.currency.decimalPlaces,
                    trailingText: price.currency.code,
                    enableTooltip: false,
                  ),
                ],
              ],
            ),
          ),
          AppSpacing.hMd,
          CustomButton.primary(
            text: 'اختيار',
            size: AppButtonSize.small,
            loading: isMutating,
            onPressed: price.isActive && !isMutating
                ? () => onSelect(price.priceId)
                : null,
          ),
        ],
      ),
    );
  }
}
