import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/widgets/inputs/custom_switch.dart';

class SmsSettingsSwitchTile extends StatelessWidget {
  const SmsSettingsSwitchTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.icon,
    this.compact = false,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool enabled;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);

    if (compact) {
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
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: enabled ? colors.onSurface : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            AppSpacing.hSm,
            CustomSwitch(
              value: value,
              activeIcon: Icons.check_circle_outline_rounded,
              inactiveIcon: Icons.sms_outlined,
              enabled: enabled,
              onChanged: enabled ? onChanged : null,
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: colors.outlineVariant.withValues(alpha: .45)),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              width: 42.r,
              height: 42.r,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: .10),
                borderRadius: AppRadius.mdRadius,
              ),
              child: Icon(icon, color: colors.primary, size: 21.r),
            ),
            AppSpacing.hMd,
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  SizedBox(height: 3.h),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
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
