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
    required this.reference,
    required this.status,
    this.statusLabel,
    required this.amount,
    required this.currencyCode,
    required this.decimalPlaces,
    this.metadata = const [],
    super.key,
  });

  final String reference;
  final String status;
  final String? statusLabel;
  final String amount;
  final String? currencyCode;
  final int decimalPlaces;
  final List<String> metadata;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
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
                      Text(reference, style: AppTypography.titleSmall),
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
                  status: status,
                  serverLabel: statusLabel,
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
                  amount: amount,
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
