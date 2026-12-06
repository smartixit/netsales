import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class BillingOverviewQuickAccess extends StatelessWidget {
  const BillingOverviewQuickAccess({
    required this.onOpenSubscriptions,
    required this.onOpenInvoices,
    required this.onOpenFinancialActivity,
    required this.onOpenBillingAccount,
    super.key,
  });

  final VoidCallback onOpenSubscriptions;
  final VoidCallback onOpenInvoices;
  final VoidCallback onOpenFinancialActivity;
  final VoidCallback onOpenBillingAccount;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('الوصول السريع', style: AppTypography.titleMedium),
          AppSpacing.vXxs,
          Text(
            'انتقل مباشرة إلى القسم الذي تريد مراجعته.',
            style: AppTypography.bodySmall.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          AppSpacing.vMd,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              CustomButton.outline(
                text: 'الاشتراكات والخطط',
                prefix: Icons.workspace_premium_outlined,
                size: AppButtonSize.small,
                onPressed: onOpenSubscriptions,
              ),
              CustomButton.outline(
                text: 'الفواتير',
                prefix: Icons.receipt_long_outlined,
                size: AppButtonSize.small,
                onPressed: onOpenInvoices,
              ),
              CustomButton.outline(
                text: 'النشاط المالي',
                prefix: Icons.account_balance_wallet_outlined,
                size: AppButtonSize.small,
                onPressed: onOpenFinancialActivity,
              ),
              CustomButton.outline(
                text: 'بيانات الحساب',
                prefix: Icons.business_outlined,
                size: AppButtonSize.small,
                onPressed: onOpenBillingAccount,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
