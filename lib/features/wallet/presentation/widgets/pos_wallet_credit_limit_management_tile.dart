import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/wallet/presentation/controllers/pos_wallet_statement_controller.dart';
import 'package:netsales/features/wallet/presentation/widgets/pos_wallet_credit_limit_sheet.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

/// إجراء إدارة التسهيل الائتماني في سياق محفظة نقطة البيع.
class PosWalletCreditLimitManagementTile extends StatelessWidget {
  const PosWalletCreditLimitManagementTile({
    required this.controller,
    super.key,
  });

  final PosWalletStatementController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.md),
      borderColor: colors.secondary.withValues(alpha: 0.2),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.secondary.withValues(alpha: 0.1),
              borderRadius: AppRadius.mdRadius,
            ),
            child: Icon(
              Icons.credit_score_rounded,
              size: 20,
              color: colors.secondary,
            ),
          ),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إدارة التسهيل الائتماني',
                  style: AppTypography.titleSmall.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                AppSpacing.vXxs,
                Text(
                  'تحديد سقف المديونية أو تعديله لنقطة البيع',
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.hXs,
          CustomButton.secondary(
            text: 'إدارة',
            prefix: Icons.tune_rounded,
            onPressed: () =>
                PosWalletCreditLimitSheet.show(context, controller),
          ),
        ],
      ),
    );
  }
}
