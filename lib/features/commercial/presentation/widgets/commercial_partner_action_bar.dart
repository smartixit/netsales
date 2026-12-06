import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';

/// شريط إجراءات مختصر: الإجراء الأساسي وفتح قائمة الإجراءات الثانوية.
class CommercialPartnerActionBar extends StatelessWidget {
  const CommercialPartnerActionBar({
    super.key,
    required this.isNetworkView,
    required this.onViewDetails,
    required this.onMoreActions,
  });

  final bool isNetworkView;
  final VoidCallback onViewDetails;
  final VoidCallback onMoreActions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: CustomButton.outline(
            text: isNetworkView ? 'ملف نقطة البيع' : 'ملف المزود',
            icon: isNetworkView
                ? Icons.storefront_rounded
                : Icons.hub_rounded,
            size: AppButtonSize.small,
            foregroundColor: colors.primary,
            borderColor: colors.primary.withValues(alpha: .6),
            onPressed: onViewDetails,
          ),
        ),
        AppSpacing.hXs,
        CustomButton.icon(
          icon: Icons.more_horiz_rounded,
          tooltip: 'المزيد من الخيارات',
          dimension: 38,
          backgroundColor: colors.surfaceContainer,
          foregroundColor: colors.onSurfaceVariant,
          borderColor: colors.outlineVariant.withValues(alpha: .6),
          onPressed: onMoreActions,
        ),
      ],
    );
  }
}
