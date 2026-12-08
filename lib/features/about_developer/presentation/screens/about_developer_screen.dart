import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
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
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CustomButton.icon(
            icon: Icons.qr_code_2_rounded,
            dimension: 48,
            tooltip: 'بطاقة الأعمال الرقمية',
            onPressed: controller.openQrCardSheet,
          ),
        ),
      ],
      body: Column(
        children: [
          DeveloperHeroBanner(controller: controller),
          SizedBox(height: 40.h, width: double.infinity),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.xxl,
                    ),
                    child: DeveloperContactDock(controller: controller),
                  ),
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
        ],
      ),
    );
  }
}
