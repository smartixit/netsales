import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/about_developer/presentation/controllers/about_developer_controller.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';

class DeveloperLegalFooter extends StatelessWidget {
  const DeveloperLegalFooter({super.key, required this.controller});

  final AboutDeveloperController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: CustomButton.secondary(
                text: 'سياسة الخصوصية',
                prefix: Icons.privacy_tip_outlined,
                onPressed: controller.openPrivacyPolicy,
              ),
            ),
            AppSpacing.hSm,
            Expanded(
              child: CustomButton.secondary(
                text: 'الشروط والتراخيص',
                prefix: Icons.gavel_rounded,
                onPressed: controller.openTermsAndLicenses,
              ),
            ),
          ],
        ),
        AppSpacing.vLg,
        Text.rich(
          TextSpan(
            text: 'صُمم وطُوّر بإتقان بواسطة ',
            style: textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
            children: [
              TextSpan(
                text: controller.profile.companyName,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
              TextSpan(
                text: ' © ${controller.copyrightYears}',
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
