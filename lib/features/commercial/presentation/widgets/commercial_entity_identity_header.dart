import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_breakpoints.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/images/custom_avatar_badge.dart';

/// Shared visual identity for Network and POS detail pages.
class CommercialEntityIdentityHeader extends StatelessWidget {
  const CommercialEntityIdentityHeader({
    super.key,
    required this.name,
    required this.reference,
    required this.logoUrl,
    required this.statusBadge,
    required this.fallbackIcon,
    required this.onCopyReference,
    this.onEdit,
    this.onDelete,
  });

  final String name;
  final String reference;
  final String? logoUrl;
  final Widget statusBadge;
  final IconData fallbackIcon;
  final VoidCallback onCopyReference;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return CustomSurfaceCard(
      icon: fallbackIcon,
      iconColor: colors.primary.withValues(alpha: 0.05),
      padding: EdgeInsets.all(AppSpacing.md),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < AppBreakpoints.mobileMax;

          final identity = Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CustomAvatarBadge(
                imageUrl: logoUrl,
                initials: TextFormatter.avatarInitials(name),
                size: AvatarBadgeSize.lg,
              ),
              AppSpacing.hMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    AppSpacing.vXs,
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        statusBadge,
                        Semantics(
                          button: true,
                          label: 'نسخ المعرف التجاري $reference',
                          child: Material(
                            color: colors.surfaceContainerHighest,
                            borderRadius: AppRadius.smRadius,
                            child: InkWell(
                              borderRadius: AppRadius.smRadius,
                              onTap: onCopyReference,
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xxs,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.tag_rounded,
                                      size: 13,
                                      color: colors.onSurfaceVariant,
                                    ),
                                    SizedBox(width: AppSpacing.xxs),
                                    Text(
                                      reference,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.copy_rounded,
                                      size: 12,
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );

          final actionButtons = <Widget>[
            if (onEdit != null)
              CustomButton.icon(
                icon: Icons.edit_outlined,
                onPressed: onEdit,
                tooltip: 'تحديث البيانات',
                size: AppButtonSize.small,
                dimension: 40,
                iconSize: 18,
                // Use the same semantic colors as CustomButton.secondary.
                backgroundColor: colors.secondaryContainer,
                foregroundColor: colors.onSecondaryContainer,
              ),
            if (onDelete != null)
              CustomButton.icon(
                icon: Icons.delete_outline_rounded,
                onPressed: onDelete,
                tooltip: 'نقل إلى المحذوفات',
                size: AppButtonSize.small,
                dimension: 40,
                iconSize: 18,
                backgroundColor: colors.errorContainer,
                foregroundColor: colors.onErrorContainer,
              ),
          ];

          if (actionButtons.isEmpty) return identity;

          final actionGroup = Wrap(
            spacing: AppSpacing.sm,
            alignment: WrapAlignment.end,
            children: actionButtons,
          );

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                identity,
                Divider(
                  height: AppSpacing.lg,
                  thickness: 0.8,
                  color: colors.outlineVariant.withValues(alpha: 0.55),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: actionGroup,
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: identity),
              AppSpacing.hMd,
              actionGroup,
            ],
          );
        },
      ),
    );
  }
}
