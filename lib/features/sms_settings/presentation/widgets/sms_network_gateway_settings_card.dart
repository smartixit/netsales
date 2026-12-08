import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/utils/form_validators.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_entity.dart';
import 'package:netsales/features/sms_settings/presentation/controllers/sms_network_settings_controller.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/inputs/custom_password_field.dart';
import 'package:netsales/widgets/inputs/custom_text_field.dart';
import 'package:netsales/features/sms_settings/presentation/widgets/sms_network_settings_sections.dart';
import 'package:netsales/features/sms_settings/presentation/widgets/sms_gateway_advanced_settings_section.dart';

class SmsNetworkGatewaySettingsCard extends StatelessWidget {
  const SmsNetworkGatewaySettingsCard({
    super.key,
    required this.controller,
    required this.settings,
    required this.enabled,
    required this.hasUnsavedChanges,
  });

  final SmsNetworkSettingsController controller;
  final SmsNetworkSettingsEntity settings;
  final bool enabled;
  final bool hasUnsavedChanges;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final gateway = settings.customGateway;
    final hasGatewayCredentials =
        gateway.hasApiToken ||
        gateway.hasRefreshToken ||
        (gateway.username?.trim().isNotEmpty == true && gateway.hasPassword);

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: .5)),
      ),
      child: settings.useCustomGateway
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: .10),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        Icons.cell_tower_rounded,
                        color: colors.primary,
                      ),
                    ),
                    AppSpacing.hSm,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'بوابة الشبكة الخاصة',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            'اختيار البوابة محدد من مسؤول المنصة',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      hasGatewayCredentials
                          ? Icons.verified_rounded
                          : Icons.warning_amber_rounded,
                      color: hasGatewayCredentials
                          ? colors.primary
                          : colors.error,
                    ),
                  ],
                ),
                AppSpacing.vMd,
                if (!hasGatewayCredentials) ...[
                  const SmsSettingsStatusNotice(
                    icon: Icons.info_outline_rounded,
                    title: 'بيانات الاعتماد غير مكتملة',
                    message: 'أدخل اسم مستخدم وكلمة مرور صالحين لحساب بوابة الرسائل حتى يتمكن الخادم من استخراج رموز المصادقة تلقائيًا.',
                    isWarning: true,
                  ),
                  AppSpacing.vMd,
                ],
                Form(
                  key: controller.gatewayFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CustomTextField(
                        controller: controller.baseUrlController,
                        label: 'رابط البوابة',
                        hint: 'https://api.sms-gate.app',
                        keyboardType: TextInputType.url,
                        textInputAction: TextInputAction.next,
                        isRequired: false,
                        enabled: enabled,
                        validator: FormValidators.customTextValidator(
                          fieldName: 'رابط البوابة',
                          isRequired: false,
                          minLength: null,
                          maxLength: 255,
                          minWordsCount: null,
                          validator: (value) {
                            final normalized = value?.trim() ?? '';
                            if (normalized.isEmpty) return null;
                            final uri = Uri.tryParse(normalized);
                            if (uri == null ||
                                uri.host.isEmpty ||
                                !{
                                  'http',
                                  'https',
                                }.contains(uri.scheme.toLowerCase())) {
                              return 'أدخل رابطًا صحيحًا يبدأ بـ https://';
                            }
                            return null;
                          },
                        ),
                      ),
                      AppSpacing.vSm,
                      CustomTextField(
                        controller: controller.usernameController,
                        label: 'اسم المستخدم',
                        hint: 'اسم مستخدم حساب البوابة',
                        textInputAction: TextInputAction.next,
                        isRequired: false,
                        enabled: enabled,
                        validator: FormValidators.customTextValidator(
                          fieldName: 'اسم المستخدم',
                          isRequired: false,
                          minLength: null,
                          maxLength: 100,
                          minWordsCount: null,
                          validator: (value) {
                            if (controller.passwordController.text.isNotEmpty &&
                                (value ?? '').trim().isEmpty) {
                              return 'اسم المستخدم مطلوب عند إدخال كلمة المرور.';
                            }
                            return null;
                          },
                        ),
                      ),
                      AppSpacing.vSm,
                      CustomPasswordField(
                        controller: controller.passwordController,
                        label: 'كلمة المرور',
                        hint: gateway.hasPassword
                            ? 'اتركه فارغًا للاحتفاظ بكلمة المرور المحفوظة'
                            : 'كلمة مرور حساب البوابة',
                        textInputAction: TextInputAction.next,
                        enabled: enabled,
                        validator: FormValidators.customTextValidator(
                          fieldName: 'كلمة المرور',
                          isRequired: false,
                          minLength: null,
                          maxLength: 255,
                          minWordsCount: null,
                          validator: (value) {
                            final username = controller.usernameController.text
                                .trim();
                            final previousUsername =
                                gateway.username?.trim() ?? '';
                            final usernameChanged =
                                username.isNotEmpty &&
                                username != previousUsername;
                            final hasStoredToken =
                                gateway.hasApiToken || gateway.hasRefreshToken;
                            if (usernameChanged && (value ?? '').isEmpty) {
                              return 'أدخل كلمة المرور للحساب الجديد.';
                            }
                            if (username.isNotEmpty &&
                                (value ?? '').isEmpty &&
                                !gateway.hasPassword &&
                                !hasStoredToken) {
                              return 'كلمة المرور مطلوبة لإكمال بيانات الاعتماد.';
                            }
                            return null;
                          },
                        ),
                      ),
                      AppSpacing.vSm,
                      CustomTextField(
                        controller: controller.deviceIdController,
                        label: 'معرّف جهاز الإرسال',
                        hint: 'معرّف الجهاز المرتبط بتطبيق SMS Gateway',
                        textInputAction: TextInputAction.done,
                        isRequired: false,
                        enabled: enabled,
                        maxLength: 21,
                        validator: FormValidators.customTextValidator(
                          fieldName: 'معرّف الجهاز',
                          isRequired: false,
                          minLength: null,
                          maxLength: 21,
                          minWordsCount: null,
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.vLg,
                SmsGatewayAdvancedSettingsSection(
                  controller: controller,
                  enabled: enabled,
                ),
                AppSpacing.vMd,
                if (hasUnsavedChanges) ...[
                  AppSpacing.vSm,
                  const SmsSettingsStatusNotice(
                    icon: Icons.info_outline_rounded,
                    title: 'توجد تغييرات غير محفوظة',
                    message: 'احفظ إعدادات البوابة أولاً. اختبار الاتصال يستخدم آخر إعدادات محفوظة على الخادم.',
                    isWarning: true,
                  ),
                ],
                CustomButton.primary(
                  text: 'حفظ إعدادات البوابة',
                  onPressed: enabled ? controller.saveGateway : null,
                  loading: controller.isSaving.value,
                  width: double.infinity,
                ),
                AppSpacing.vXs,
                Text(
                  'تتم إدارة رموز الوصول والتجديد تلقائيًا وبشكل آمن بواسطة الخادم.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.cloud_done_outlined,
                  color: colors.primary,
                  size: 22,
                ),
                AppSpacing.hSm,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'بوابة النظام العامة',
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      AppSpacing.vXs,
                      Text(
                        'هذه الشبكة تستخدم بوابة الرسائل التي اعتمدها مسؤول المنصة. لا يمكن تغيير نوع البوابة أو بيانات اعتمادها من هذه الشاشة.',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
