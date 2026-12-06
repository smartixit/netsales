import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/formatters/billing_plan_interval_formatter.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_info_list_tile.dart';
import 'package:netsales/widgets/indicators/custom_interactive_amount_text.dart';

class BillingPlanPriceOptionTile extends StatelessWidget {
  const BillingPlanPriceOptionTile({
    required this.price,
    required this.isMutating,
    required this.onSelect,
    super.key,
  });

  final Map<String, dynamic> price;
  final bool isMutating;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final id = (price['price_id'] as num?)?.toInt();
    final rawCurrency = price['currency'];
    final currency = rawCurrency is Map
        ? Map<String, dynamic>.from(rawCurrency)
        : const <String, dynamic>{};
    final currencyCode = currency['code']?.toString();
    final decimalPlaces = (currency['decimal_places'] as num?)?.toInt() ?? 2;
    final amount = price['unit_amount'] ?? price['unit_amount_minor'] ?? '—';
    final setupFee = price['setup_fee']?.toString();
    final hasSetupFee = setupFee != null &&
        setupFee.trim().isNotEmpty &&
        setupFee.trim() != '0';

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
                  amount: amount,
                  currencyCode: currencyCode,
                  decimalPlaces: decimalPlaces,
                  trailingText: currencyCode,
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
                    amount: setupFee,
                    currencyCode: currencyCode,
                    decimalPlaces: decimalPlaces,
                    trailingText: currencyCode,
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
            onPressed: id == null || isMutating ? null : () => onSelect(id),
          ),
        ],
      ),
    );
  }
}
