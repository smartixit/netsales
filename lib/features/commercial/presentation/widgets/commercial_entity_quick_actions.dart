import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_breakpoints.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

/// A navigation action displayed in a commercial entity detail page.
class CommercialEntityQuickAction {
  const CommercialEntityQuickAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;
}

/// Responsive presentation of the actions available for a Network or POS.
class CommercialEntityQuickActions extends StatelessWidget {
  const CommercialEntityQuickActions({
    super.key,
    required this.items,
  });

  final List<CommercialEntityQuickAction> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = AppBreakpoints.columnsFor(context)
            .clamp(1, items.length)
            .toInt();
        final spacing = AppBreakpoints.gridGutter(context);
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items
              .map(
                (item) => SizedBox(
                  width: itemWidth,
                  child: _QuickActionTile(item: item),
                ),
              )
              .toList(growable: false),
        );
      },
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.item});

  final CommercialEntityQuickAction item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = item.isPrimary ? colors.primary : colors.secondary;

    return CustomSurfaceCard(
      onTap: item.onTap,
      padding: EdgeInsets.all(AppSpacing.md),
      borderColor: item.isPrimary
          ? colors.primary.withValues(alpha: 0.25)
          : null,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: AppRadius.mdRadius,
            ),
            child: Icon(item.icon, size: 20, color: accent),
          ),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  item.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_left_rounded,
            size: 18,
            color: colors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
