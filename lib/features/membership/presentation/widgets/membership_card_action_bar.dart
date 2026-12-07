import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';

/// Compact secondary-action affordance for a member row.
class MembershipCardActionBar extends StatelessWidget {
  const MembershipCardActionBar({
    super.key,
    this.onMoreActions,
  });

  final VoidCallback? onMoreActions;

  @override
  Widget build(BuildContext context) {
    if (onMoreActions == null) return const SizedBox.shrink();

    final colors = context.colors;
    return CustomButton.icon(
      icon: Icons.more_horiz_rounded,
      tooltip: 'المزيد من الخيارات',
      dimension: 36.r,
      backgroundColor: colors.surfaceContainerHighest.withValues(alpha: .55),
      foregroundColor: colors.onSurfaceVariant,
      borderColor: colors.outlineVariant.withValues(alpha: .55),
      onPressed: onMoreActions,
    );
  }
}
