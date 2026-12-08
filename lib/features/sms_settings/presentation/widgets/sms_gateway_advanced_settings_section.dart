import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/sms_settings/presentation/controllers/sms_network_settings_controller.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/dividers/custom_divider.dart';
import 'package:netsales/widgets/indicators/custom_segmented_bar.dart';
import 'package:netsales/widgets/inputs/custom_numeric_stepper.dart';
import 'package:netsales/widgets/inputs/custom_switch.dart';

/// Advanced device and delivery options for a network-specific SMS gateway.
///
/// The section is intentionally a single continuous surface composition. It
/// reuses shared controls and delegates all state changes to the GetX controller.
class SmsGatewayAdvancedSettingsSection extends StatelessWidget {
  const SmsGatewayAdvancedSettingsSection({
    super.key,
    required this.controller,
    required this.enabled,
  });

  final SmsNetworkSettingsController controller;
  final bool enabled;

  // CustomSegmentedBar follows the ambient RTL reading direction. Reverse
  // the data order so the visual positions remain SIM 1 (left) → SIM 3 (right).
  static const List<CustomSegmentItem> _simOptions = [
    CustomSegmentItem(label: 'SIM 3'),
    CustomSegmentItem(label: 'SIM 2'),
    CustomSegmentItem(label: 'SIM 1'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Obx(() {
      final simNumber = controller.simNumber.value;
      final skipPhoneValidation = controller.skipPhoneValidation.value;
      final deviceActiveWithin = controller.deviceActiveWithin.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeading(
            title: 'أولاً: شريحة الإرسال (SIM Number)',
            description: 'اختيار شريحة الاتصال التي سيستخدمها جهاز الإرسال.',
          ),
          AppSpacing.vMd,
          IgnorePointer(
            ignoring: !enabled,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: enabled ? 1 : 0.5,
              child: CustomSegmentedBar(
                selectedIndex: 3 - simNumber,
                onSegmentChanged: (index) => controller.setSimNumber(3 - index),
                items: _simOptions,
              ),
            ),
          ),
          AppSpacing.vSm,
          Text(
            'القيم المسموحة حالياً: 1–3. يجب أن تكون الشريحة المختارة موجودة فعلياً في الجهاز.',
            textAlign: TextAlign.start,
            style: AppTypography.bodySmall.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          AppSpacing.vLg,
          const CustomDivider(),
          AppSpacing.vLg,
          _SectionHeading(
            title: 'ثانياً: تجاوز التحقق من رقم الهاتف',
            description:
                'يسمح للبوابة بقبول أرقام لا تطابق تنسيق E.164 المعتاد.',
          ),
          AppSpacing.vMd,
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تجاوز التحقق من التنسيق',
                      style: AppTypography.titleSmall.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    AppSpacing.vXxs,
                    Text(
                      skipPhoneValidation
                          ? 'مفعّل — ستتجاوز البوابة فحص تنسيق الرقم.'
                          : 'معطّل — ستطبق البوابة التحقق المعتاد.',
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.hSm,
              CustomStatusBadge(
                label: skipPhoneValidation ? 'مفعّل' : 'معطّل',
                tone: skipPhoneValidation
                    ? SemanticTone.warning
                    : SemanticTone.neutral,
                isCompact: true,
              ),
              AppSpacing.hSm,
              CustomSwitch(
                value: skipPhoneValidation,
                enabled: enabled,
                onChanged: enabled ? controller.setSkipPhoneValidation : null,
              ),
            ],
          ),
          AppSpacing.vSm,
          Text(
            'القيمة الافتراضية false؛ لا يُنصح بتجاوز التحقق دون حاجة واضحة.',
            textAlign: TextAlign.start,
            style: AppTypography.bodySmall.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          AppSpacing.vLg,
          const CustomDivider(),
          AppSpacing.vLg,
          _SectionHeading(
            title: 'ثالثاً: حداثة نشاط جهاز الإرسال',
            description: 'تصفية أجهزة الإرسال وفق آخر نشاط لها، بوحدة الساعات.',
          ),
          AppSpacing.vMd,
          CustomNumericStepper(
            value: deviceActiveWithin,
            minValue: 0,
            step: 1,
            unitLabel: 'ساعة',
            semanticLabel: 'مدة حداثة نشاط جهاز الإرسال',
            incrementTooltip: 'زيادة مدة النشاط ساعة واحدة',
            decrementTooltip: 'تقليل مدة النشاط ساعة واحدة',
            enabled: enabled,
            onChanged: controller.setDeviceActiveWithin,
          ),
          AppSpacing.vXs,
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            child: Text(
              deviceActiveWithin == 0
                  ? 'بدون تصفية حسب النشاط'
                  : 'يشترط نشاط جهاز الإرسال خلال آخر $deviceActiveWithin ساعة',
              key: ValueKey<int>(deviceActiveWithin),
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.titleMedium.copyWith(color: colors.onSurface),
        ),
        AppSpacing.vXs,
        Text(
          description,
          style: AppTypography.bodyMedium.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
