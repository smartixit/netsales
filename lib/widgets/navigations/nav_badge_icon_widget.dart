import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_motion.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/navigations/custom_floating_nav_item.dart';

/// ودجت أيقونة التبويب مع شارة التنبيهات المستقلة (NavBadgeIconWidget)
class NavBadgeIconWidget extends StatelessWidget {
  final CustomFloatingNavItem item;
  final bool isSelected;

  const NavBadgeIconWidget({
    super.key,
    required this.item,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final badgeCount = item.badgeCount ?? 0;

    final iconWidget = AnimatedSwitcher(
      duration: AppMotion.fast,
      switchInCurve: AppMotion.springy,
      switchOutCurve: AppMotion.standard,
      transitionBuilder: (child, animation) {
        return ScaleTransition(
          scale: animation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: Icon(
        isSelected ? item.activeIcon : item.icon,
        key: ValueKey('${item.label}_${isSelected ? 'active' : 'inactive'}'),
        color: isSelected
            ? colors.primary
            : colors.onSurfaceVariant.withValues(alpha: 0.75),
        size: 22.r,
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        iconWidget,
        PositionedDirectional(
          top: -2.h,
          end: -6.w,
          child: Semantics(
            label: badgeCount > 0
                ? 'طلبات قيد الانتظار: $badgeCount'
                : null,
            liveRegion: badgeCount > 0,
            child: AnimatedSwitcher(
              duration: AppMotion.fast,
              switchInCurve: AppMotion.springy,
              switchOutCurve: AppMotion.standard,
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: animation,
                  child: FadeTransition(opacity: animation, child: child),
                );
              },
              child: badgeCount > 0
                  ? Container(
                      key: ValueKey('badge_$badgeCount'),
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.xxs,
                        vertical: 1.h,
                      ),
                      decoration: BoxDecoration(
                        color: colors.error,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      constraints: BoxConstraints(
                        minWidth: 14.r,
                        minHeight: 14.r,
                      ),
                      child: Text(
                        badgeCount > 99 ? '99+' : '$badgeCount',
                        textAlign: TextAlign.center,
                        style: AppTypography.labelSmall.copyWith(
                          color: colors.onError,
                          fontSize: 9.sp,
                          height: 1.1,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('badge_empty')),
            ),
          ),
        ),
      ],
    );
  }
}
