import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/utils/form_validators.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_message_preference.dart';
import 'package:netsales/features/sms_settings/presentation/controllers/sms_network_settings_controller.dart';
import 'package:netsales/features/sms_settings/presentation/widgets/sms_settings_switch_tile.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/dialogs/custom_dialog.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';
import 'package:netsales/widgets/inputs/custom_password_field.dart';
import 'package:netsales/widgets/inputs/custom_phone_field.dart';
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
      actions: [
        Obx(() {
          final settings = controller.settings.value;
          final canTest =
              settings != null &&
              settings.platformSmsEnabled &&
              settings.isNetworkActive &&
              settings.isEnabled &&
              !controller.isMutating.value;

          return CustomButton.icon(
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
                      message:
                          'أدخل رقم الهاتف الذي تريد إرسال رسالة تجريبية إليه.',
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
            final hasGatewayCredentials =
                settings.customGateway.hasApiToken ||
                settings.customGateway.hasRefreshToken ||
                (settings.customGateway.username?.trim().isNotEmpty == true &&
                    settings.customGateway.hasPassword);

            return SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _NetworkIdentityCard(
                    networkName: settings.networkName,
                    networkIsActive: settings.isNetworkActive,
                    smsEnabled: settings.isEnabled,
                    platformSmsEnabled: settings.platformSmsEnabled,
                  ),
                  if (!settings.isNetworkActive) ...[
                    AppSpacing.vSm,
                    _StatusNotice(
                      icon: Icons.pause_circle_outline_rounded,
                      title: 'الشبكة غير نشطة',
                      message:
                          'إعدادات الرسائل متاحة للعرض فقط حتى إعادة تنشيط الشبكة.',
                      isWarning: true,
                    ),
                  ],
                  if (!settings.platformSmsEnabled) ...[
                    AppSpacing.vSm,
                    const _StatusNotice(
                      icon: Icons.sms_failed_outlined,
                      title: 'خدمة الرسائل متوقفة من المنصة',
                      message:
                          'لن يتم إرسال الرسائل أو اختبار البوابة حتى يعيد مسؤول المنصة تفعيل الخدمة.',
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
                    onChanged: canEdit
                        ? controller.updateNetworkEnabled
                        : null,
                  ),
                  AppSpacing.vXl,
                  const _SmsSectionHeading(
                    title: 'أنواع الإشعارات',
                    subtitle:
                        'اختر الأحداث التي تستدعي إرسال رسالة نصية لمستخدمي الشبكة.',
                    icon: Icons.notifications_active_outlined,
                  ),
                  AppSpacing.vSm,
                  _SmsPreferenceGroup(
                    title: 'العمليات المالية',
                    children: [
                      SmsSettingsSwitchTile(
                        title: 'سندات القبض',
                        compact: true,
                        value:
                            settings.messageTypes[SmsMessagePreference.receipt] ??
                            false,
                        enabled: canEdit,
                        onChanged: canEdit
                            ? (value) => controller.updateMessagePreference(
                                SmsMessagePreference.receipt,
                                value,
                              )
                            : null,
                      ),
                      _PreferenceDivider(),
                      SmsSettingsSwitchTile(
                        title: 'سندات الدفع',
                        compact: true,
                        value:
                            settings.messageTypes[SmsMessagePreference.payment] ??
                            false,
                        enabled: canEdit,
                        onChanged: canEdit
                            ? (value) => controller.updateMessagePreference(
                                SmsMessagePreference.payment,
                                value,
                              )
                            : null,
                      ),
                      _PreferenceDivider(),
                      SmsSettingsSwitchTile(
                        title: 'سحب نقطة البيع',
                        compact: true,
                        value:
                            settings.messageTypes[SmsMessagePreference.posWithdraw] ??
                            false,
                        enabled: canEdit,
                        onChanged: canEdit
                            ? (value) => controller.updateMessagePreference(
                                SmsMessagePreference.posWithdraw,
                                value,
                              )
                            : null,
                      ),
                      _PreferenceDivider(),
                      SmsSettingsSwitchTile(
                        title: 'المصروفات',
                        compact: true,
                        value:
                            settings.messageTypes[SmsMessagePreference.expense] ??
                            false,
                        enabled: canEdit,
                        onChanged: canEdit
                            ? (value) => controller.updateMessagePreference(
                                SmsMessagePreference.expense,
                                value,
                              )
                            : null,
                      ),
                      _PreferenceDivider(),
                      SmsSettingsSwitchTile(
                        title: 'فواتير المبيعات',
                        compact: true,
                        value:
                            settings.messageTypes[SmsMessagePreference.saleInvoice] ??
                            false,
                        enabled: canEdit,
                        onChanged: canEdit
                            ? (value) => controller.updateMessagePreference(
                                SmsMessagePreference.saleInvoice,
                                value,
                              )
                            : null,
                      ),
                    ],
                  ),
                  AppSpacing.vSm,
                  _SmsPreferenceGroup(
                    title: 'التنبيهات التشغيلية',
                    children: [
                      SmsSettingsSwitchTile(
                        title: 'طلبات الباقات',
                        compact: true,
                        value:
                            settings.messageTypes[SmsMessagePreference.voucherRequest] ??
                            false,
                        enabled: canEdit,
                        onChanged: canEdit
                            ? (value) => controller.updateMessagePreference(
                                SmsMessagePreference.voucherRequest,
                                value,
                              )
                            : null,
                      ),
                      _PreferenceDivider(),
                      SmsSettingsSwitchTile(
                        title: 'انخفاض الرصيد',
                        compact: true,
                        value:
                            settings.messageTypes[SmsMessagePreference.lowBalance] ??
                            false,
                        enabled: canEdit,
                        onChanged: canEdit
                            ? (value) => controller.updateMessagePreference(
                                SmsMessagePreference.lowBalance,
                                value,
                              )
                            : null,
                      ),
                    ],
                  ),
                  AppSpacing.vSm,
                  _SmsPreferenceGroup(
                    title: 'الملخصات الدورية',
                    children: [
                      SmsSettingsSwitchTile(
                        title: 'الملخص اليومي',
                        compact: true,
                        value:
                            settings.messageTypes[SmsMessagePreference.dailySummary] ??
                            false,
                        enabled: canEdit,
                        onChanged: canEdit
                            ? (value) => controller.updateMessagePreference(
                                SmsMessagePreference.dailySummary,
                                value,
                              )
                            : null,
                      ),
                      _PreferenceDivider(),
                      SmsSettingsSwitchTile(
                        title: 'الملخص الشهري',
                        compact: true,
                        value:
                            settings.messageTypes[SmsMessagePreference.monthlySummary] ??
                            false,
                        enabled: canEdit,
                        onChanged: canEdit
                            ? (value) => controller.updateMessagePreference(
                                SmsMessagePreference.monthlySummary,
                                value,
                              )
                            : null,
                      ),
                    ],
                  ),
                  AppSpacing.vXl,
                  const _SmsSectionHeading(
                    title: 'بوابة الإرسال',
                    subtitle:
                        'بيانات الاتصال بحساب بوابة الرسائل والجهاز المرتبط بها.',
                    icon: Icons.settings_input_antenna_outlined,
                  ),
                  AppSpacing.vSm,
                  Container(
                    padding: EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: context.colors.outlineVariant.withValues(
                          alpha: .5,
                        ),
                      ),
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
                                      color: context.colors.primary.withValues(
                                        alpha: .10,
                                      ),
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Icon(
                                      Icons.cell_tower_rounded,
                                      color: context.colors.primary,
                                    ),
                                  ),
                                  AppSpacing.hSm,
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'بوابة الشبكة الخاصة',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        Text(
                                          'اختيار البوابة محدد من مسؤول المنصة',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: context
                                                    .colors
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    hasGatewayCredentials
                                        ? Icons.verified_rounded
                                        : Icons.warning_amber_rounded,
                                    color: hasGatewayCredentials
                                        ? context.colors.primary
                                        : context.colors.error,
                                  ),
                                ],
                              ),
                              AppSpacing.vMd,
                              if (!hasGatewayCredentials) ...[
                                _StatusNotice(
                                  icon: Icons.info_outline_rounded,
                                  title: 'بيانات الاعتماد غير مكتملة',
                                  message:
                                      'أدخل اسم مستخدم وكلمة مرور صالحين لحساب بوابة الرسائل حتى يتمكن الخادم من استخراج رموز المصادقة تلقائيًا.',
                                  isWarning: true,
                                ),
                                AppSpacing.vMd,
                              ],
                              Form(
                                key: controller.gatewayFormKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    CustomTextField(
                                      controller: controller.baseUrlController,
                                      label: 'رابط البوابة',
                                      hint: 'https://api.sms-gate.app',
                                      keyboardType: TextInputType.url,
                                      textInputAction: TextInputAction.next,
                                      isRequired: false,
                                      enabled: canEdit,
                                      validator:
                                          FormValidators.customTextValidator(
                                            fieldName: 'رابط البوابة',
                                            isRequired: false,
                                            minLength: null,
                                            maxLength: 255,
                                            minWordsCount: null,
                                            validator: (value) {
                                              final normalized =
                                                  value?.trim() ?? '';
                                              if (normalized.isEmpty) {
                                                return null;
                                              }
                                              final uri = Uri.tryParse(
                                                normalized,
                                              );
                                              if (uri == null ||
                                                  uri.host.isEmpty ||
                                                  !{
                                                    'http',
                                                    'https',
                                                  }.contains(
                                                    uri.scheme.toLowerCase(),
                                                  )) {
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
                                      enabled: canEdit,
                                      validator:
                                          FormValidators.customTextValidator(
                                            fieldName: 'اسم المستخدم',
                                            isRequired: false,
                                            minLength: null,
                                            maxLength: 100,
                                            minWordsCount: null,
                                            validator: (value) {
                                              if (controller
                                                      .passwordController
                                                      .text
                                                      .isNotEmpty &&
                                                  (value ?? '')
                                                      .trim()
                                                      .isEmpty) {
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
                                      hint: settings.customGateway.hasPassword
                                          ? 'اتركه فارغًا للاحتفاظ بكلمة المرور المحفوظة'
                                          : 'كلمة مرور حساب البوابة',
                                      textInputAction: TextInputAction.next,
                                      enabled: canEdit,
                                      validator:
                                          FormValidators.customTextValidator(
                                            fieldName: 'كلمة المرور',
                                            isRequired: false,
                                            minLength: null,
                                            maxLength: 255,
                                            minWordsCount: null,
                                            validator: (value) {
                                              final username = controller
                                                  .usernameController
                                                  .text
                                                  .trim();
                                              final previousUsername =
                                                  settings.customGateway.username
                                                      ?.trim() ??
                                                  '';
                                              final usernameChanged =
                                                  username.isNotEmpty &&
                                                  username != previousUsername;
                                              final hasStoredToken =
                                                  settings.customGateway
                                                      .hasApiToken ||
                                                  settings.customGateway
                                                      .hasRefreshToken;
                                              final hasSavedPassword =
                                                  settings.customGateway
                                                      .hasPassword;
                                              if (usernameChanged &&
                                                  (value ?? '').isEmpty) {
                                                return 'أدخل كلمة المرور للحساب الجديد.';
                                              }
                                              if (username.isNotEmpty &&
                                                  (value ?? '').isEmpty &&
                                                  !hasSavedPassword &&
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
                                      enabled: canEdit,
                                      validator:
                                          FormValidators.customTextValidator(
                                            fieldName: 'معرّف الجهاز',
                                            isRequired: false,
                                            minLength: null,
                                            maxLength: 100,
                                            minWordsCount: null,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              AppSpacing.vMd,
                              CustomButton.primary(
                                text: 'حفظ إعدادات البوابة',
                                onPressed: canEdit ? controller.saveGateway : null,
                                loading: controller.isSaving.value,
                                width: double.infinity,
                              ),
                              AppSpacing.vXs,
                              Text(
                                'تتم إدارة رموز الوصول والتجديد تلقائيًا وبشكل آمن بواسطة الخادم.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: context.colors.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.cloud_done_outlined,
                                color: context.colors.primary,
                                size: 22,
                              ),
                              AppSpacing.hSm,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'بوابة النظام العامة',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    AppSpacing.vXs,
                                    Text(
                                      'هذه الشبكة تستخدم بوابة الرسائل التي اعتمدها مسؤول المنصة. لا يمكن تغيير نوع البوابة أو بيانات اعتمادها من هذه الشاشة.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: context
                                                .colors
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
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

class _NetworkIdentityCard extends StatelessWidget {
  const _NetworkIdentityCard({
    required this.networkName,
    required this.networkIsActive,
    required this.smsEnabled,
    required this.platformSmsEnabled,
  });

  final String networkName;
  final bool networkIsActive;
  final bool smsEnabled;
  final bool platformSmsEnabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final statusColor = networkIsActive && platformSmsEnabled && smsEnabled
        ? colors.primary
        : colors.onSurfaceVariant;

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: .5),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: .035),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: .11),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.cell_tower_rounded,
              size: 25,
              color: colors.primary,
            ),
          ),
          AppSpacing.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  networkName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                AppSpacing.vXs,
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    AppSpacing.hXs,
                    Flexible(
                      child: Text(
                        !networkIsActive
                            ? 'الشبكة غير نشطة'
                            : !platformSmsEnabled
                            ? 'خدمة الرسائل متوقفة'
                            : smsEnabled
                            ? 'الرسائل مفعّلة'
                            : 'الرسائل متوقفة',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SmsSectionHeading extends StatelessWidget {
  const _SmsSectionHeading({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: context.colors.primary, size: 21),
        AppSpacing.hSm,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: context.colors.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              AppSpacing.vXs,
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SmsPreferenceGroup extends StatelessWidget {
  const _SmsPreferenceGroup({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: .55),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: .025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Text(
              title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          ...children,
          AppSpacing.vXs,
        ],
      ),
    );
  }
}

class _PreferenceDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: AppSpacing.md,
      endIndent: AppSpacing.md,
      color: context.colors.outlineVariant.withValues(alpha: .38),
    );
  }
}

class _StatusNotice extends StatelessWidget {
  const _StatusNotice({
    required this.icon,
    required this.title,
    required this.message,
    this.isWarning = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = isWarning ? colors.error : colors.primary;

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: (isWarning ? colors.errorContainer : colors.primaryContainer)
            .withValues(alpha: .42),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: .22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 20),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                AppSpacing.vXs,
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
