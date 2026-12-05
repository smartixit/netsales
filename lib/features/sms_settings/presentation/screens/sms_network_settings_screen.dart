import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_message_preference.dart';
import 'package:netsales/features/sms_settings/presentation/controllers/sms_network_settings_controller.dart';
import 'package:netsales/features/sms_settings/presentation/widgets/sms_settings_switch_tile.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';
import 'package:netsales/widgets/inputs/custom_text_field.dart';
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
                      itemCount: 4,
                      cardHeight: 118,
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

            return SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    settings.networkName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: context.colors.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  AppSpacing.vMd,
                  if (!settings.isNetworkActive) _NetworkInactiveWarning(),
                  if (!settings.platformSmsEnabled) _PlatformWarning(),
                  SmsSettingsSwitchTile(
                    title: 'تفعيل الرسائل لهذه الشبكة',
                    value: settings.isEnabled,
                    icon: Icons.sms_outlined,
                    enabled:
                        settings.isNetworkActive &&
                        !controller.isMutating.value,
                    onChanged: settings.isNetworkActive
                        ? (value) => controller.updateNetworkEnabled(value)
                        : null,
                  ),
                  AppSpacing.vLg,
                  Text(
                    'أنواع الإشعارات',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: context.colors.onSurface,
                    ),
                  ),
                  AppSpacing.vSm,
                  ..._messageTypes.entries.map(
                    (entry) => Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.sm),
                      child: SmsSettingsSwitchTile(
                        title: entry.value,
                        value: settings.messageTypes[entry.key] ?? false,
                        enabled:
                            settings.isNetworkActive &&
                            !controller.isMutating.value,
                        onChanged: settings.isNetworkActive
                            ? (value) => controller.updateMessagePreference(
                                entry.key,
                                value,
                              )
                            : null,
                      ),
                    ),
                  ),
                  AppSpacing.vLg,
                  Text(
                    'بوابة الإرسال',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: context.colors.onSurface,
                    ),
                  ),
                  AppSpacing.vSm,
                  Container(
                    padding: EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      settings.useCustomGateway
                          ? 'بوابة الشبكة الخاصة معتمدة من مسؤول المنصة. يمكنك إدارة بيانات اعتمادها دون تغيير نوع البوابة.'
                          : 'مسؤول المنصة حدّد بوابة النظام العامة لهذه الشبكة. لا يمكن تغيير اختيار البوابة من حساب الشبكة.',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: context.colors.onSurfaceVariant),
                    ),
                  ),
                  if (settings.useCustomGateway) ...[
                    if (!settings.customGateway.hasApiToken &&
                        !settings.customGateway.hasRefreshToken &&
                        !settings.customGateway.hasPassword)
                      Padding(
                        padding: EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Text(
                          'بيانات اعتماد البوابة غير مكتملة؛ لن ينجح الإرسال حتى تضبط بيانات صالحة.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: context.colors.error,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    AppSpacing.vMd,
                    CustomTextField(
                      controller: controller.baseUrlController,
                      label: 'رابط البوابة',
                      hint: 'https://gateway.example',
                      keyboardType: TextInputType.url,
                      isRequired: false,
                      enabled:
                          settings.isNetworkActive &&
                          !controller.isMutating.value,
                    ),
                    AppSpacing.vSm,
                    CustomTextField(
                      controller: controller.usernameController,
                      label: 'اسم المستخدم',
                      isRequired: false,
                      enabled:
                          settings.isNetworkActive &&
                          !controller.isMutating.value,
                    ),
                    AppSpacing.vSm,
                    CustomTextField(
                      controller: controller.passwordController,
                      label: 'كلمة المرور',
                      obscureText: true,
                      isRequired: false,
                      enabled:
                          settings.isNetworkActive &&
                          !controller.isMutating.value,
                    ),
                    AppSpacing.vSm,
                    CustomTextField(
                      controller: controller.apiTokenController,
                      label: 'رمز الوصول',
                      obscureText: true,
                      isRequired: false,
                      enabled:
                          settings.isNetworkActive &&
                          !controller.isMutating.value,
                    ),
                    AppSpacing.vSm,
                    CustomTextField(
                      controller: controller.refreshTokenController,
                      label: 'رمز التجديد',
                      obscureText: true,
                      isRequired: false,
                      enabled:
                          settings.isNetworkActive &&
                          !controller.isMutating.value,
                    ),
                    AppSpacing.vSm,
                    CustomTextField(
                      controller: controller.deviceIdController,
                      label: 'معرّف الجهاز',
                      isRequired: false,
                      enabled:
                          settings.isNetworkActive &&
                          !controller.isMutating.value,
                    ),
                    AppSpacing.vMd,
                    CustomButton.primary(
                      text: 'حفظ إعدادات البوابة',
                      onPressed:
                          settings.isNetworkActive &&
                              !controller.isMutating.value
                          ? controller.saveGateway
                          : null,
                      loading: controller.isSaving.value,
                      width: double.infinity,
                    ),
                  ] else ...[
                    Container(
                      padding: EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: context.colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'بوابة النظام العامة هي بوابة الإرسال المحددة لهذه الشبكة.',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: context.colors.onSurfaceVariant),
                      ),
                    ),
                  ],
                  AppSpacing.vLg,
                  if (!settings.isEnabled)
                    Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Text(
                        'فعّل الرسائل لهذه الشبكة قبل اختبار البوابة.',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: context.colors.onSurfaceVariant),
                      ),
                    ),
                  Text(
                    'اختبار البوابة',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: context.colors.onSurface,
                    ),
                  ),
                  AppSpacing.vSm,
                  CustomTextField(
                    controller: controller.phoneController,
                    label: 'رقم الهاتف للاختبار',
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
                    ],
                    enabled:
                        settings.platformSmsEnabled &&
                        settings.isNetworkActive &&
                        settings.isEnabled &&
                        !controller.isMutating.value,
                  ),
                  AppSpacing.vSm,
                  CustomButton.secondary(
                    text: 'إرسال رسالة تجريبية',
                    onPressed:
                        settings.platformSmsEnabled &&
                            settings.isNetworkActive &&
                            settings.isEnabled &&
                            !controller.isMutating.value
                        ? controller.testGateway
                        : null,
                    loading: controller.isTesting.value,
                    width: double.infinity,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  static const Map<SmsMessagePreference, String> _messageTypes = {
    SmsMessagePreference.receipt: 'سندات القبض',
    SmsMessagePreference.payment: 'سندات الدفع',
    SmsMessagePreference.posWithdraw: 'سحب نقطة البيع',
    SmsMessagePreference.expense: 'المصروفات',
    SmsMessagePreference.saleInvoice: 'فواتير المبيعات',
    SmsMessagePreference.voucherRequest: 'طلبات الباقات',
    SmsMessagePreference.lowBalance: 'انخفاض الرصيد',
    SmsMessagePreference.dailySummary: 'الملخص اليومي',
    SmsMessagePreference.monthlySummary: 'الملخص الشهري',
  };
}

class _NetworkInactiveWarning extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          'هذه الشبكة غير نشطة حالياً؛ إعداداتها متاحة للعرض فقط.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.colors.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _PlatformWarning extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: context.colors.errorContainer.withValues(alpha: .5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          'خدمة الرسائل معطّلة على مستوى المنصة؛ لن يتم إرسال الرسائل حالياً.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.colors.onSurface),
        ),
      ),
    );
  }
}
