import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/sms_settings/presentation/controllers/sms_network_settings_controller.dart';
import 'package:netsales/features/sms_settings/presentation/widgets/sms_network_gateway_settings_card.dart';
import 'package:netsales/features/sms_settings/presentation/widgets/sms_network_settings_sections.dart';
import 'package:netsales/features/sms_settings/presentation/widgets/sms_settings_switch_tile.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/dialogs/custom_dialog.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';
import 'package:netsales/widgets/inputs/custom_phone_field.dart';
import 'package:netsales/widgets/layouts/custom_refreshable_page.dart';

class SmsNetworkSettingsScreen extends GetView<SmsNetworkSettingsController> {
  const SmsNetworkSettingsScreen({super.key});

  @override
  String? get tag => Get.parameters['id'];

  @override
  Widget build(BuildContext context) {
    return CustomAppScaffold(
      applyDefaultContentPadding: true,
      appBarTitle: 'إعدادات الشبكة',
      actions: [
        Obx(() {
          final settings = controller.settings.value;
          final canTest =
              settings != null &&
              settings.platformSmsEnabled &&
              settings.isNetworkActive &&
              settings.isEnabled &&
              !controller.isMutating.value;

          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: CustomButton.icon(
              icon: Icons.send_rounded,
              tooltip: 'اختبار بوابة الرسائل',
              dimension: 40,
              foregroundColor: context.colors.primary,
              backgroundColor: context.colors.primary.withValues(alpha: .09),
              enabled: canTest,
              onPressed: canTest
                  ? () async {
                      final confirmed = await CustomDialog.show(
                        type: DialogType.custom,
                        title: 'اختبار بوابة الرسائل',
                        message: 'أدخل رقم الهاتف الذي تريد إرسال رسالة تجريبية إليه.',
                        content: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Form(
                            key: controller.testPhoneFormKey,
                            child: CustomPhoneField(
                              controller: controller.phoneController,
                              label: 'رقم الهاتف',
                              textInputAction: TextInputAction.done,
                              autofocus: true,
                            ),
                          ),
                        ),
                        confirmLabel: 'إرسال الرسالة',
                        cancelLabel: 'إلغاء',
                        autoCloseOnConfirm: false,
                        onConfirm: () {
                          if (controller.testPhoneFormKey.currentState
                                  ?.validate() ==
                              true) {
                            Get.back(result: true);
                          }
                        },
                      );

                      if (confirmed == true) {
                        await controller.testGateway();
                      }
                    }
                  : null,
            ),
          );
        }),
      ],
      body: CustomRefreshablePage.slivers(
        maxContentWidth: 720,
        scrollKey: PageStorageKey<String>(
          'sms-network-settings-${controller.networkId}',
        ),
        onRefresh: controller.loadSettings,
        slivers: [
          Obx(() {
            final settings = controller.settings.value;
            if (settings == null) {
              if (controller.isLoading.value) {
                return const SliverToBoxAdapter(
                  child: CustomStateView.loading(
                    presentation: CustomStatePresentation.skeletonOnly,
                    skeleton: CustomStateSkeleton(
                      layout: CustomStateSkeletonLayout.list,
                      itemCount: 3,
                      cardHeight: 112,
                      hasLeading: true,
                    ),
                  ),
                );
              }

              return SliverToBoxAdapter(
                child: CustomErrorState.boxed(
                  title: 'تعذر تحميل إعدادات الشبكة',
                  subtitle:
                      controller.errorMessage.value ?? 'تعذر تحميل الإعدادات.',
                  onRetry: controller.loadSettings,
                ),
              );
            }

            final canEdit =
                settings.isNetworkActive && !controller.isMutating.value;

            return SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SmsNetworkIdentityCard(
                    networkName: settings.networkName,
                    networkIsActive: settings.isNetworkActive,
                    smsEnabled: settings.isEnabled,
                    platformSmsEnabled: settings.platformSmsEnabled,
                  ),
                  if (!settings.isNetworkActive) ...[
                    AppSpacing.vSm,
                    const SmsSettingsStatusNotice(
                      icon: Icons.pause_circle_outline_rounded,
                      title: 'الشبكة غير نشطة',
                      message: 'إعدادات الرسائل متاحة للعرض فقط حتى إعادة تنشيط الشبكة.',
                      isWarning: true,
                    ),
                  ],
                  if (!settings.platformSmsEnabled) ...[
                    AppSpacing.vSm,
                    const SmsSettingsStatusNotice(
                      icon: Icons.sms_failed_outlined,
                      title: 'خدمة الرسائل متوقفة من المنصة',
                      message: 'لن يتم إرسال الرسائل أو اختبار البوابة حتى يعيد مسؤول المنصة تفعيل الخدمة.',
                      isWarning: true,
                    ),
                  ],
                  AppSpacing.vLg,
                  SmsSettingsSwitchTile(
                    title: 'تفعيل الرسائل لهذه الشبكة',
                    subtitle: 'التحكم في إرسال جميع إشعارات الشبكة',
                    value: settings.isEnabled,
                    icon: Icons.sms_outlined,
                    enabled: canEdit,
                    onChanged: canEdit ? controller.updateNetworkEnabled : null,
                  ),
                  AppSpacing.vXl,
                  const SmsSettingsSectionHeading(
                    title: 'أنواع الإشعارات',
                    subtitle: 'اختر الأحداث التي تستدعي إرسال رسالة نصية لمستخدمي الشبكة.',
                    icon: Icons.notifications_active_outlined,
                  ),
                  AppSpacing.vSm,
                  SmsNotificationPreferencesSection(
                    settings: settings,
                    enabled: canEdit,
                    onChanged: controller.updateMessagePreference,
                  ),
                  AppSpacing.vLg,
                  const SmsSettingsSectionHeading(
                    title: 'بوابة الإرسال',
                    subtitle: 'بيانات الاتصال بحساب بوابة الرسائل والجهاز المرتبط بها.',
                    icon: Icons.settings_input_antenna_outlined,
                  ),
                  AppSpacing.vSm,
                  SmsNetworkGatewaySettingsCard(
                    controller: controller,
                    settings: settings,
                    enabled: canEdit,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
