import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/indicators/custom_segmented_bar.dart';

/// Account notice and primary section navigation for the billing workspace.
class BillingWorkspaceNavigation extends StatelessWidget {
  const BillingWorkspaceNavigation({
    required this.controller,
    required this.selectedIndex,
    super.key,
  });

  final BillingController controller;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomSurfaceCard(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          backgroundColor: colors.infoContainer.withValues(alpha: 0.38),
          borderColor: colors.info.withValues(alpha: 0.14),
          child: Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 17,
                color: colors.info,
              ),
              AppSpacing.hSm,
              Expanded(
                child: Text(
                  'كل حساب يحتفظ بأرصدته حسب عملته. طلب الدفع قيد المراجعة لا يُحتسب مدفوعاً قبل اعتماده.',
                  style: AppTypography.caption.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
        AppSpacing.vMd,
        CustomSegmentedBar(
          selectedIndex: selectedIndex,
          onSegmentChanged: controller.selectWorkspaceTab,
          compact: true,
          items: const [
            CustomSegmentItem(
              label: 'الرئيسية',
              icon: Icons.grid_view_rounded,
            ),
            CustomSegmentItem(
              label: 'اشتراكي',
              icon: Icons.workspace_premium_outlined,
            ),
            CustomSegmentItem(
              label: 'الفواتير',
              icon: Icons.receipt_long_outlined,
            ),
            CustomSegmentItem(
              label: 'النشاط',
              icon: Icons.account_balance_wallet_outlined,
            ),
            CustomSegmentItem(
              label: 'حسابي',
              icon: Icons.business_outlined,
            ),
          ],
        ),
      ],
    );
  }
}
