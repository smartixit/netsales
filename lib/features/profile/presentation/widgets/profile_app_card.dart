import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/profile/presentation/controllers/profile_controller.dart';
import 'package:netsales/features/profile/presentation/widgets/profile_seetings_tile.dart';
import 'package:netsales/features/profile/presentation/widgets/profile_settings_group.dart';

class ProfileAppCard extends GetView<ProfileController> {
  const ProfileAppCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ProfileSettingsGroup(
      title: 'التطبيق',
      children: [
        ProfileSettingsTile(
          icon: Icons.sms_outlined,
          title: 'إعدادات الرسائل النصية',
          subtitle: 'ضبط إعدادات إشعارات الرسائل النصية',
          color: colors.primary,
          onTap: controller.goToSmsSettings,
        ),
        ProfileSettingsTile(
          icon: Icons.system_update_alt_rounded,
          title: 'التحقق من التحديثات',
          subtitle: 'التأكد من وجود إصدار جديد للتطبيق',
          color: colors.tertiary,
          // onTap: controller.checkForUpdates,
        ),
        ProfileSettingsTile(
          icon: Icons.info_outline_rounded,
          title: 'إصدار التطبيق',
          subtitle: controller.displayAppVersion,
          color: colors.secondary,
          trailing: SizedBox.shrink(),
        ),
        ProfileSettingsTile(
          icon: Icons.code_rounded,
          title: 'عن المطور',
          subtitle: 'شركة التطوير ومعلومات التواصل',
          color: colors.primary,
          onTap: controller.goToAboutDeveloper,
        ),
        Obx(
          () => ProfileSettingsTile(
            icon: Icons.cleaning_services_outlined,
            title: 'ذاكرة التخزين المؤقت',
            subtitle: controller.appCacheSize.value.isEmpty
                ? 'جاري الحساب...'
                : 'الحجم الحالي: ${controller.appCacheSize.value}',
            color: colors.secondary,
            trailing: controller.isClearingCache.value
                ? SizedBox.square(
                    dimension: 20.r,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.primary,
                    ),
                  )
                : Icon(Icons.delete_outline_rounded, color: colors.error),
            onTap: controller.confirmClearAppCacheDialog,
          ),
        ),
      ],
    );
  }
}
