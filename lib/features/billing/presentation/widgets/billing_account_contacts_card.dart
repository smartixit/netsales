import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_contact_entity.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_contact_tile.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_dialogs.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';

class BillingAccountContactsCard extends StatelessWidget {
  const BillingAccountContactsCard({
    required this.controller,
    required this.contacts,
    super.key,
  });

  final BillingController controller;
  final List<BillingAccountContactEntity> contacts;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('جهات الاتصال', style: AppTypography.titleMedium),
                    AppSpacing.vXxs,
                    Text(
                      'الأشخاص الذين يستقبلون مراسلات الفوترة.',
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  contacts.length.toString(),
                  style: AppTypography.labelMedium,
                ),
              ),
            ],
          ),
          AppSpacing.vMd,
          if (contacts.isEmpty)
            const CustomEmptyState.compact(
              title: 'لا توجد جهات اتصال مسجلة',
              subtitle: 'أضف جهة اتصال لاستقبال إشعارات الفواتير.',
            )
          else
            for (var index = 0; index < contacts.length; index++) ...[
              if (index > 0) AppSpacing.vSm,
              BillingContactTile(
                controller: controller,
                contact: contacts[index],
              ),
            ],
          AppSpacing.vMd,
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: CustomButton.outline(
              text: 'إضافة جهة اتصال',
              size: AppButtonSize.small,
              prefix: Icons.person_add_alt_1_outlined,
              onPressed: controller.isMutating.value
                  ? null
                  : () => BillingDialogs.addContact(controller),
            ),
          ),
        ],
      ),
    );
  }
}
