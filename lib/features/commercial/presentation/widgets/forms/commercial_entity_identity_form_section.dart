import 'dart:io';

import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/utils/form_validators.dart';
import 'package:netsales/features/commercial/presentation/widgets/forms/commercial_entity_form_section_header.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/inputs/custom_text_field.dart';
import 'package:netsales/widgets/pickers/custom_image_picker.dart';

class CommercialEntityIdentityFormSection extends StatelessWidget {
  const CommercialEntityIdentityFormSection({
    super.key,
    required this.entityLabel,
    required this.nameController,
    required this.logo,
    this.existingLogoUrl,
  });

  final String entityLabel;
  final TextEditingController nameController;
  final ValueNotifier<File?> logo;
  final String? existingLogoUrl;

  @override
  Widget build(BuildContext context) {
    final nameLabel = 'اسم $entityLabel';

    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CommercialEntityFormSectionHeader(
            title: 'الهوية والشعار',
            icon: Icons.badge_outlined,
          ),
          AppSpacing.vMd,
          CustomImagePicker.logo(
            label: 'شعار $entityLabel',
            hint: 'صورة اختيارية حتى 2MB',
            valueListenable: logo,
            existingImageUrl: existingLogoUrl,
          ),
          AppSpacing.vMd,
          CustomTextField(
            controller: nameController,
            label: nameLabel,
            validator: FormValidators.required(fieldName: nameLabel),
          ),
        ],
      ),
    );
  }
}
