import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/features/membership/domain/entities/workspace_member_entity.dart';
import 'package:netsales/widgets/badges/custom_chip.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/images/custom_avatar_badge.dart';

/// Compact, tappable member row used inside the shared roster surface.
class MembershipCard extends StatelessWidget {
  const MembershipCard({
    super.key,
    required this.member,
    required this.onTap,
    required this.actions,
  });

  final WorkspaceMemberEntity member;
  final VoidCallback onTap;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final status = EnumPresentationRegistry.resolveMembershipStatus(
      member.status,
      serverLabel: member.statusLabel,
    );
    final role = EnumPresentationRegistry.resolveRoleKey(
      member.typedRoleKey,
      serverLabel: member.role?.roleName ?? member.displayRoleName,
    );

    return Material(
      color: colors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(14.r, 12.r, 14.r, 12.r),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CustomAvatarBadge(
                imageUrl: member.user?.profilePictureUrl,
                initials: TextFormatter.avatarInitials(
                  member.displayFullName,
                  maxChars: 2,
                  fallback: 'نت',
                ),
                size: AvatarBadgeSize.md,
                hasPulse: false,
              ),
              AppSpacing.hSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            member.displayFullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        AppSpacing.hXs,
                        CustomStatusBadge.fromPresentation(
                          status,
                          isCompact: true,
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.xxs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CustomChip.fromPresentation(role, isCompact: true),
                        if (member.isOwner)
                          const CustomStatusBadge(
                            label: 'مالك مساحة العمل',
                            tone: SemanticTone.primary,
                            icon: Icons.workspace_premium_rounded,
                            isCompact: true,
                          ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.phone_outlined,
                              size: 13.r,
                              color: colors.onSurfaceVariant,
                            ),
                            AppSpacing.hXxs,
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: 145.r),
                              child: Text(
                                member.displayPhoneNumber,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.event_outlined,
                              size: 13.r,
                              color: colors.onSurfaceVariant,
                            ),
                            AppSpacing.hXxs,
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: 150.r),
                              child: Text(
                                member.formattedJoinedDate,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AppSpacing.hXs,
              actions,
            ],
          ),
        ),
      ),
    );
  }
}
