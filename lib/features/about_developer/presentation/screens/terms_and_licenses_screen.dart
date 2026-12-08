import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/features/about_developer/presentation/controllers/about_developer_controller.dart';
import 'package:netsales/features/about_developer/presentation/widgets/legal_document_view.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';

class TermsAndLicensesScreen extends GetView<AboutDeveloperController> {
  const TermsAndLicensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomAppScaffold(
      appBarTitle: 'الشروط والتراخيص',
      useSurfaceMesh: false,
      showBackButton: true,
      body: LegalDocumentView(
        document: controller.profile.termsAndLicenses,
        headerIcon: Icons.gavel_rounded,
        footerWidget: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomButton.primary(
              text: 'استعراض تراخيص المكونات البرمجية',
              prefix: Icons.layers_outlined,
              onPressed: () => showLicensePage(
                context: context,
                applicationName: controller.appName,
                applicationVersion: controller.displayVersion,
                applicationLegalese:
                    '© ${controller.copyrightYears} ${controller.profile.companyName}',
              ),
            ),
            AppSpacing.vSm,
            CustomButton.secondary(
              text: 'التواصل للاستفسارات القانونية',
              prefix: Icons.email_outlined,
              onPressed: controller.sendSupportEmail,
            ),
          ],
        ),
      ),
    );
  }
}
