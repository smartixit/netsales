import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/utils/form_validators.dart';
import 'package:netsales/features/commercial/presentation/widgets/forms/commercial_entity_form_section_header.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/inputs/custom_text_field.dart';

class PosContactFormSection extends StatelessWidget {
  const PosContactFormSection({
    super.key,
    required this.emailController,
  });

  final TextEditingController emailController;

  @override
  Widget build(BuildContext context) {
    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CommercialEntityFormSectionHeader(
            title: 'التواصل',
            icon: Icons.contact_mail_outlined,
          ),
          AppSpacing.vMd,
          CustomTextField(
            controller: emailController,
            label: 'البريد الإلكتروني',
            isRequired: false,
            keyboardType: TextInputType.emailAddress,
            validator: FormValidators.emailValidator(
              fieldName: 'البريد الإلكتروني',
              isRequired: false,
            ),
          ),
        ],
      ),
    );
  }
}
