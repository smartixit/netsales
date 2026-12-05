import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/actions/custom_feature_action.dart';
import 'package:netsales/widgets/layouts/custom_grid_view.dart';

class WorkspaceFunctionAccessItem {
  const WorkspaceFunctionAccessItem({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;
}

/// Task-oriented secondary destinations shown in the workspace dashboard.
class WorkspaceFunctionAccessSection extends StatelessWidget {
  const WorkspaceFunctionAccessSection({
    super.key,
    required this.title,
    required this.subtitle,
    required this.items,
  });

  final String title;
  final String subtitle;
  final List<WorkspaceFunctionAccessItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: AppTypography.titleSmall.copyWith(
            color: colors.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
        AppSpacing.vXxs,
        Text(
          subtitle,
          style: AppTypography.bodySmall.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        AppSpacing.vSm,
        CustomGridView<WorkspaceFunctionAccessItem>(
          items: items,
          minItemWidth: 148,
          maxItemWidth: 220,
          mainAxisSpacing: AppSpacing.sm,
          crossAxisSpacing: AppSpacing.sm,
          mainAxisExtent: 128,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, item, index) => CustomFeatureAction.grid(
            title: item.title,
            icon: item.icon,
            colorIndex: index,
            onPressed: item.onTap,
          ),
        ),
      ],
    );
  }
}
