import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';

/// Compact editorial introduction for the membership directory.
class MembershipDirectoryHeader extends StatelessWidget {
  const MembershipDirectoryHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.embedded,
    required this.canAddMember,
    required this.onAddMember,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool embedded;
  final bool canAddMember;
  final VoidCallback onAddMember;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 15.r, color: colors.primary),
                    AppSpacing.hXxs,
                    Text(
                      'إدارة الوصول',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  embedded ? title : 'دليل الفريق',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3.r),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (canAddMember) ...[
            AppSpacing.hSm,
            CustomButton.primary(
              text: 'إضافة عضو',
              icon: Icons.person_add_alt_1_rounded,
              size: AppButtonSize.small,
              onPressed: onAddMember,
            ),
          ],
        ],
      ),
    );
  }
}
