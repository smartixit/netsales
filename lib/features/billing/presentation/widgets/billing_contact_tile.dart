import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_contact_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_contact_input_entity.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_dialogs.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class BillingContactTile extends StatelessWidget {
  const BillingContactTile({
    required this.controller,
    required this.contact,
    super.key,
  });

  final BillingController controller;
  final BillingAccountContactEntity contact;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final contactDetails = [
      contact.email,
      contact.phone,
      if (contact.receivesInvoices) 'تستقبل الفواتير',
    ].where((value) => value != null && value.toString().isNotEmpty).join(' · ');

    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: AppRadius.mdRadius,
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  size: 19,
                  color: colors.onPrimaryContainer,
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            contact.name,
                            style: AppTypography.titleSmall,
                          ),
                        ),
                        if (contact.isPrimary)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: colors.success.withValues(alpha: 0.12),
                              borderRadius: AppRadius.fullRadius,
                            ),
                            child: Text(
                              'أساسية',
                              style: AppTypography.labelSmall.copyWith(
                                color: colors.success,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (contactDetails.isNotEmpty) ...[
                      AppSpacing.vXxs,
                      Text(
                        contactDetails,
                        style: AppTypography.bodySmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.vSm,
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              if (!contact.isPrimary)
                CustomButton.text(
                  text: 'تعيين أساسية',
                  size: AppButtonSize.small,
                  foregroundColor: colors.primary,
                  onPressed: () => controller.updateContact(
                    contact.contactId,
                    BillingAccountContactInputEntity(
                      name: contact.name,
                      email: contact.email,
                      phone: contact.phone,
                      isPrimary: true,
                      receivesInvoices: contact.receivesInvoices,
                    ),
                  ),
                ),
              CustomButton.text(
                text: 'تعديل',
                size: AppButtonSize.small,
                prefix: Icons.edit_outlined,
                foregroundColor: colors.primary,
                onPressed: () => BillingDialogs.editContact(controller, contact),
              ),
              CustomButton.text(
                text: 'حذف',
                size: AppButtonSize.small,
                prefix: Icons.delete_outline_rounded,
                foregroundColor: colors.error,
                onPressed: () =>
                    BillingDialogs.deleteContact(controller, contact.contactId),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
