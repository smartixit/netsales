import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_message_preference.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_settings_entity.dart';
import 'package:netsales/widgets/inputs/custom_switch.dart';

class SmsNetworkIdentityCard extends StatelessWidget {
  const SmsNetworkIdentityCard({
    super.key,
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

class SmsSettingsSectionHeading extends StatelessWidget {
  const SmsSettingsSectionHeading({
    super.key,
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

class SmsSettingsStatusNotice extends StatelessWidget {
  const SmsSettingsStatusNotice({
    super.key,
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

class SmsNotificationPreferencesSection extends StatelessWidget {
  const SmsNotificationPreferencesSection({
    super.key,
    required this.settings,
    required this.enabled,
    required this.onChanged,
  });

  final SmsNetworkSettingsEntity settings;
  final bool enabled;
  final Future<bool> Function(SmsMessagePreference, bool) onChanged;

  static const Map<SmsMessagePreference, String> _labels = {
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

  static const Map<String, List<SmsMessagePreference>> _groups = {
    'العمليات المالية': [
      SmsMessagePreference.receipt,
      SmsMessagePreference.payment,
      SmsMessagePreference.posWithdraw,
      SmsMessagePreference.expense,
      SmsMessagePreference.saleInvoice,
    ],
    'التنبيهات التشغيلية': [
      SmsMessagePreference.voucherRequest,
      SmsMessagePreference.lowBalance,
    ],
    'الملخصات الدورية': [
      SmsMessagePreference.dailySummary,
      SmsMessagePreference.monthlySummary,
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _groups.entries
          .map(
            (group) => Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.sm),
              child: _SmsPreferenceGroup(
                title: group.key,
                children: group.value
                    .map(
                      (preference) => _SmsPreferenceRow(
                        title: _labels[preference]!,
                        value:
                            settings.messageTypes[preference] ?? false,
                        enabled: enabled,
                        onChanged: (value) => onChanged(preference, value),
                      ),
                    )
                    .toList(),
              ),
            ),
          )
          .toList(),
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
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0) _SmsPreferenceDivider(),
            children[index],
          ],
          AppSpacing.vXs,
        ],
      ),
    );
  }
}

class _SmsPreferenceRow extends StatelessWidget {
  const _SmsPreferenceRow({
    required this.title,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: enabled ? colors.onSurface : colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          AppSpacing.hSm,
          CustomSwitch(
            value: value,
            enabled: enabled,
            onChanged: enabled ? onChanged : null,
          ),
        ],
      ),
    );
  }
}

class _SmsPreferenceDivider extends StatelessWidget {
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
