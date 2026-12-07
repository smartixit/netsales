import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_card_action_bar.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

/// Member-scoped action choices rendered inside the shared bottom-sheet shell.
class MemberActionsSheet extends StatelessWidget {
  const MemberActionsSheet({
    super.key,
    required this.items,
    required this.onSelect,
  });

  final List<CustomBottomSheetActionItem> items;
  final ValueChanged<CustomBottomSheetActionItem> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: items.map((item) {
        final itemColor = item.isDestructive
            ? colors.error
            : (item.iconColor ?? colors.primary);

        return Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.sm),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: () => onSelect(item),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: item.isDestructive
                      ? colors.error.withValues(alpha: .08)
                      : colors.surfaceContainer.withValues(alpha: .35),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: item.isDestructive
                        ? colors.error.withValues(alpha: .2)
                        : colors.outlineVariant.withValues(alpha: .2),
                    width: 1.w,
                  ),
                ),
                child: Row(
                  children: [
                    if (item.icon != null) ...[
                      Container(
                        width: 38.r,
                        height: 38.r,
                        decoration: BoxDecoration(
                          color: itemColor.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Center(
                          child: item.icon is IconData
                              ? Icon(
                                  item.icon as IconData,
                                  size: 20.r,
                                  color: itemColor,
                                )
                              : item.icon as Widget,
                        ),
                      ),
                      AppSpacing.hSm,
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.title,
                            style: AppTypography.bodyMedium.copyWith(
                              color: item.isDestructive
                                  ? colors.error
                                  : colors.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (item.subtitle != null) ...[
                            AppSpacing.vXxs,
                            Text(
                              item.subtitle!,
                              style: AppTypography.bodySmall.copyWith(
                                color: item.isDestructive
                                    ? colors.error.withValues(alpha: .8)
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (item.trailing != null)
                      item.trailing!
                    else
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20.r,
                        color: colors.onSurfaceVariant,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
