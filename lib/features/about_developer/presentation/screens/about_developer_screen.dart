import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/features/about_developer/presentation/controllers/about_developer_controller.dart';
import 'package:netsales/features/about_developer/presentation/widgets/developer_contact_dock.dart';
import 'package:netsales/features/about_developer/presentation/widgets/developer_hero_banner.dart';
import 'package:netsales/features/about_developer/presentation/widgets/developer_info_card.dart';
import 'package:netsales/features/about_developer/presentation/widgets/developer_legal_footer.dart';
import 'package:netsales/features/about_developer/presentation/widgets/developer_package_info_card.dart';
import 'package:netsales/features/about_developer/presentation/widgets/developer_value_section.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';

class AboutDeveloperScreen extends GetView<AboutDeveloperController> {
  const AboutDeveloperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomAppScaffold(
      appBarTitle: 'عن المطور',
      showBackButton: true,
      actions: [
        CustomButton.icon(
          icon: Icons.qr_code_2_rounded,
          tooltip: 'بطاقة الأعمال الرقمية',
          onPressed: controller.openQrCardSheet,
        ),
      ],
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            DeveloperHeroBanner(controller: controller),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                46.h,
                AppSpacing.md,
                AppSpacing.xxl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DeveloperContactDock(controller: controller),
                      AppSpacing.vMd,
                      DeveloperValueSection(controller: controller),
                      AppSpacing.vMd,
                      DeveloperPackageInfoCard(controller: controller),
                      AppSpacing.vMd,
                      DeveloperInfoCard(controller: controller),
                      AppSpacing.vLg,
                      DeveloperLegalFooter(controller: controller),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
