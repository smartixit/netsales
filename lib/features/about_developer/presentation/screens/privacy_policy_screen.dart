import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/features/about_developer/presentation/controllers/about_developer_controller.dart';
import 'package:netsales/features/about_developer/presentation/widgets/legal_document_view.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';

class PrivacyPolicyScreen extends GetView<AboutDeveloperController> {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomAppScaffold(
      appBarTitle: 'سياسة الخصوصية',
      useSurfaceMesh: false,
      showBackButton: true,
      body: LegalDocumentView(
        document: controller.profile.privacyPolicy,
        headerIcon: Icons.privacy_tip_outlined,
        footerWidget: CustomButton.secondary(
          text: 'التواصل مع فريق الخصوصية والدعم',
          prefix: Icons.mail_outline_rounded,
          onPressed: controller.sendSupportEmail,
        ),
      ),
    );
  }
}
