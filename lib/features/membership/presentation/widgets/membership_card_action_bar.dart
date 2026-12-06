import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';

/// شريط إجراءات موحد لعضويات Network وPOS مع اختلاف النصوص فقط.
class MembershipCardActionBar extends StatelessWidget {
  const MembershipCardActionBar({
    super.key,
    required this.isNetworkView,
    required this.isActive,
    required this.isOwner,
    required this.onDetails,
    required this.onMoreActions,
    this.onChangeRole,
    this.onToggleStatus,
    this.onRemove,
  });

  final bool isNetworkView;
  final bool isActive;
  final bool isOwner;
  final VoidCallback onDetails;
  final VoidCallback onMoreActions;
  final VoidCallback? onChangeRole;
  final VoidCallback? onToggleStatus;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: CustomButton.outline(
            text: 'عرض الملف التعريفي',
            icon: Icons.person_outline_rounded,
            size: AppButtonSize.small,
            foregroundColor: colors.primary,
            borderColor: colors.primary.withValues(alpha: .5),
            onPressed: onDetails,
          ),
        ),
        AppSpacing.hXs,
        CustomButton.icon(
          icon: Icons.more_horiz_rounded,
          tooltip: 'المزيد من الخيارات',
          dimension: 38.r,
          backgroundColor: colors.surfaceContainer,
          foregroundColor: colors.onSurfaceVariant,
          borderColor: colors.outlineVariant.withValues(alpha: .6),
          onPressed: onMoreActions,
        ),
      ],
    );
  }
}
