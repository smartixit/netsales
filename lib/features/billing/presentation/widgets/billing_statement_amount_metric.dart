import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/indicators/custom_interactive_amount_text.dart';

class BillingStatementAmountMetric extends StatelessWidget {
  const BillingStatementAmountMetric({
    required this.label,
    required this.amount,
    required this.currencyCode,
    required this.decimalPlaces,
    super.key,
  });

  final String label;
  final Object? amount;
  final String currencyCode;
  final int decimalPlaces;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        AppSpacing.vXxs,
        CustomInteractiveAmountText(
          amount: amount ?? '—',
          currencyCode: currencyCode,
          decimalPlaces: decimalPlaces,
          enableTooltip: false,
          trailingText: currencyCode,
        ),
      ],
    );
  }
}
