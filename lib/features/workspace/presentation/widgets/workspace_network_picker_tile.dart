import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/workspace/presentation/models/workspace_network_picker_item_view_model.dart';
import 'package:netsales/widgets/images/custom_avatar_badge.dart';
import 'package:netsales/widgets/images/custom_cached_image.dart';
import 'package:netsales/widgets/indicators/custom_pulsing_indicator.dart';
import 'package:netsales/widgets/interactions/custom_interactive_bounce.dart';

/// بطاقة اختيار شبكة واحدة داخل النافذة السفلية (WorkspaceNetworkPickerTile)
class WorkspaceNetworkPickerTile extends StatelessWidget {
  final WorkspaceNetworkPickerItemViewModel item;
  final bool isSelected;
  final VoidCallback onTap;

  const WorkspaceNetworkPickerTile({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final initials = item.initials;

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: CustomInteractiveBounce(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: isSelected
                ? colors.primary.withValues(alpha: isDark ? 0.15 : 0.08)
                : (isDark ? colors.surfaceContainerLow : colors.surface),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: isSelected
                  ? colors.primary
                  : (isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : colors.outlineVariant.withValues(alpha: 0.8)),
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: [
              if (isSelected)
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
            ],
          ),
          child: Row(
            children: [
              // لوجو أو أيقونة الشبكة
              CustomAvatarBadge(
                imageUrl: item.logoUrl,
                initials: initials,
                customDimension: 42,
              ),
              SizedBox(width: AppSpacing.md),

              // اسم الشبكة وموقعها
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleSmall.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (item.isActive) ...[
                          SizedBox(width: 6.w),
                          CustomPulsingIndicator(
                            color: colors.success,
                            size: 5.r,
                            enablePing: false,
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              // شارة التحديد
              if (isSelected)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_rounded,
                        size: 13.r,
                        color: colors.onPrimary,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        'نشطة',
                        style: TextStyle(
                          color: colors.onPrimary,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12.r,
                  color: colors.onSurfaceVariant.withValues(alpha: 0.5),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
