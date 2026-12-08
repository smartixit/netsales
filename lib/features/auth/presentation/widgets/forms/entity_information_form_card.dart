import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_elevation.dart';
import 'package:netsales/core/themes/app_motion.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/form_validators.dart';
import 'package:netsales/features/auth/presentation/controllers/administrative_location_state.dart';
import 'package:netsales/features/auth/presentation/widgets/forms/administrative_location_fields.dart';
import 'package:netsales/widgets/inputs/custom_text_field.dart';
import 'package:netsales/widgets/pickers/custom_image_picker.dart';

/// Canonical entity-information form card used by registration and commercial
/// Network/POS create/edit flows.
class EntityInformationFormCard extends StatelessWidget {
  const EntityInformationFormCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.logo,
    required this.imageLabel,
    this.existingLogoUrl,
    required this.nameController,
    required this.nameLabel,
    required this.nameHint,
    required this.nameIcon,
    required this.locationState,
    required this.addressController,
    required this.addressHint,
    required this.addressFieldName,
    required this.emailController,
    required this.emailLabel,
    required this.emailHint,
    required this.emailFieldName,
    this.stepLabel,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final ValueListenable<File?> logo;
  final String imageLabel;
  final String? existingLogoUrl;
  final TextEditingController nameController;
  final String nameLabel;
  final String nameHint;
  final IconData nameIcon;
  final AdministrativeLocationState locationState;
  final TextEditingController addressController;
  final String addressHint;
  final String addressFieldName;
  final TextEditingController emailController;
  final String emailLabel;
  final String emailHint;
  final String emailFieldName;
  final String? stepLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
          padding: EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.3),
            ),
            boxShadow: AppElevation.level1(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 36.r,
                    height: 36.r,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(icon, color: colors.primary, size: 20.r),
                  ),
                  AppSpacing.hSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTypography.titleMedium.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        AppSpacing.vXxs,
                        Text(
                          subtitle,
                          style: AppTypography.labelSmall.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (stepLabel != null)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest.withValues(
                          alpha: 0.4,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        stepLabel!,
                        style: AppTypography.labelSmall.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              AppSpacing.vLg,
              CustomImagePicker.logo(
                label: imageLabel,
                hint: 'PNG, JPG حتى 2MB (اختياري)',
                valueListenable: logo,
                existingImageUrl: existingLogoUrl,
              ),
              AppSpacing.vMd,
              CustomTextField(
                controller: nameController,
                label: nameLabel,
                hint: nameHint,
                textInputAction: TextInputAction.next,
                prefixIcon: Icon(nameIcon, size: 20.r),
                validator: FormValidators.nameValidator(
                  fieldName: nameLabel,
                  minWordsCount: 2,
                  maxWordsCount: 6,
                ),
              ),
              AppSpacing.vMd,
              AdministrativeLocationFields(state: locationState),
              AppSpacing.vMd,
              CustomTextField(
                controller: addressController,
                label: 'العنوان التفصيلي',
                hint: addressHint,
                textInputAction: TextInputAction.next,
                prefixIcon: Icon(Icons.place_outlined, size: 20.r),
                validator: FormValidators.addressValidator(
                  fieldName: addressFieldName,
                  isRequired: true,
                ),
              ),
              AppSpacing.vMd,
              CustomTextField(
                controller: emailController,
                label: emailLabel,
                hint: emailHint,
                prefixIcon: Icon(Icons.alternate_email_rounded, size: 20.r),
                keyboardType: TextInputType.emailAddress,
                isRequired: false,
                textInputAction: TextInputAction.next,
                validator: FormValidators.emailValidator(
                  fieldName: emailFieldName,
                  isRequired: false,
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: AppMotion.normal)
        .slideY(
          begin: 0.1,
          end: 0,
          duration: AppMotion.normal,
          curve: AppMotion.emphasized,
        );
  }
}
