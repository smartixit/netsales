import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/enums/role_key.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/profile/presentation/controllers/profile_controller.dart';
import 'package:netsales/features/profile/presentation/widgets/profile_seetings_tile.dart';
import 'package:netsales/features/profile/presentation/widgets/profile_settings_group.dart';

class ProfileSmsSettingsCard extends GetView<ProfileController> {
  const ProfileSmsSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.profile.value?.primaryRoleKey != RoleKey.networkOwner) {
        return const SizedBox.shrink();
      }

      return Column(
        children: [
          ProfileSettingsGroup(
            title: 'إدارة الشبكة',
            children: [
              ProfileSettingsTile(
                icon: Icons.sms_outlined,
                title: 'إعدادات الرسائل النصية',
                color: context.colors.primary,
                onTap: controller.goToSmsSettings,
              ),
            ],
          ),
          AppSpacing.vLg,
        ],
      );
    });
  }
}
