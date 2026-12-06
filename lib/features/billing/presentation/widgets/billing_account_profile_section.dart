import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_breakpoints.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_entity.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_account_contacts_card.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_account_details_card.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_account_other_currency_card.dart';

class BillingAccountProfileSection extends StatelessWidget {
  const BillingAccountProfileSection({
    required this.controller,
    required this.account,
    super.key,
  });

  final BillingController controller;
  final BillingAccountEntity account;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            top: AppSpacing.md,
            bottom: AppSpacing.md,
            start: AppSpacing.xs,
            end: AppSpacing.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('بيانات حساب الفوترة', style: AppTypography.titleMedium),
              AppSpacing.vXxs,
              Text(
                'راجع بيانات الحساب، وجهات الاتصال، والحسابات المرتبطة بالعملات الأخرى.',
                style: AppTypography.bodySmall.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final details = BillingAccountDetailsCard(
              controller: controller,
              account: account,
            );
            final contacts = BillingAccountContactsCard(
              controller: controller,
              contacts: account.contacts,
            );

            if (constraints.maxWidth >= AppBreakpoints.tabletMax) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 11, child: details),
                  AppSpacing.hLg,
                  Expanded(flex: 10, child: contacts),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                details,
                AppSpacing.vMd,
                contacts,
              ],
            );
          },
        ),
        AppSpacing.vMd,
        BillingAccountOtherCurrencyCard(controller: controller),
      ],
    );
  }
}
