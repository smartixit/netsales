import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_breakpoints.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_entity.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/inputs/custom_dropdown.dart';

/// Responsive heading and account-level actions for the billing workspace.
class BillingWorkspaceHeader extends StatelessWidget {
  const BillingWorkspaceHeader({
    required this.controller,
    required this.account,
    super.key,
  });

  final BillingController controller;
  final BillingAccountEntity? account;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < AppBreakpoints.tabletMax;
        final heading = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الفوترة والاشتراك', style: AppTypography.titleLarge),
            AppSpacing.vXxs,
            Text(
              account == null
                  ? 'أنشئ حساب الفوترة لإدارة خطط شبكتك وفواتيرها.'
                  : '${account!.legalName} · ${account!.accountNumber}',
              style: AppTypography.bodySmall.copyWith(
                color: colors.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        );

        final actions = Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CustomButton.text(
              text: 'التقارير',
              prefix: Icons.analytics_outlined,
              size: AppButtonSize.small,
              onPressed: controller.openReports,
            ),
            CustomButton.outline(
              text: 'تحديث',
              prefix: Icons.refresh_rounded,
              size: AppButtonSize.small,
              loading: controller.isLoading.value,
              onPressed: controller.isLoading.value
                  ? null
                  : controller.refreshActiveTab,
            ),
          ],
        );

        final accountSelector = CustomDropdown<int>(
          items: controller.accounts
              .map(
                (billingAccount) => DropdownItem<int>(
                  value: billingAccount.billingAccountId,
                  child: Text(
                    '${billingAccount.defaultCurrency.code} · ${billingAccount.accountNumber}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(growable: false),
          rxValue: controller.selectedAccountId,
          onChanged: controller.selectAccount,
          label: 'حساب الفوترة',
          hint: 'اختر حساب الفوترة',
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading,
              AppSpacing.vMd,
              if (controller.accounts.length > 1) accountSelector,
              AppSpacing.vSm,
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: actions,
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: heading),
            if (controller.accounts.length > 1) ...[
              SizedBox(width: 280, child: accountSelector),
              AppSpacing.hMd,
            ],
            actions,
          ],
        );
      },
    );
  }
}
