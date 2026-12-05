import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/sms_settings/domain/entities/sms_network_entity.dart';
import 'package:netsales/widgets/inputs/custom_switch.dart';

class SmsNetworkTile extends StatelessWidget {
  const SmsNetworkTile({
    super.key,
    required this.network,
    required this.platformSmsEnabled,
    required this.isUpdating,
    required this.onTap,
    required this.onChanged,
  });

  final SmsNetworkEntity network;
  final bool platformSmsEnabled;
  final bool isUpdating;
  final VoidCallback onTap;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final statusText = !network.isActive
        ? 'الشبكة غير نشطة'
        : !network.isEnabled
        ? 'معطّلة للشبكة'
        : !platformSmsEnabled
        ? 'موقوفة من المنصة'
        : !network.hasEnabledTypes
        ? 'لا توجد أنواع مفعّلة'
        : 'الرسائل تعمل';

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
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: AppRadius.mdRadius,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      Container(
                        width: 44.r,
                        height: 44.r,
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: .10),
                          borderRadius: AppRadius.mdRadius,
                        ),
                        child: Icon(
                          Icons.wifi_tethering,
                          color: colors.primary,
                          size: 23.r,
                        ),
                      ),
                      AppSpacing.hMd,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              network.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.onSurface,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Row(
                              children: [
                                Container(
                                  width: 7.r,
                                  height: 7.r,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: network.effectiveEnabled
                                        ? colors.primary
                                        : colors.outline,
                                  ),
                                ),
                                SizedBox(width: 6.w),
                                Flexible(
                                  child: Text(
                                    statusText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_left_rounded,
                        color: colors.onSurfaceVariant,
                        size: 22.r,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          AppSpacing.hSm,
          CustomSwitch(
            value: network.isEnabled,
            enabled: !isUpdating && network.isActive,
            onChanged: !isUpdating && network.isActive ? onChanged : null,
          ),
        ],
      ),
    );
  }
}
