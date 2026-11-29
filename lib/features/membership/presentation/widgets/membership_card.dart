import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/features/membership/domain/entities/workspace_member_entity.dart';
import 'package:netsales/widgets/badges/custom_chip.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/cards/custom_executive_card.dart';
import 'package:netsales/widgets/cards/executive_card_header.dart';
import 'package:netsales/widgets/images/custom_avatar_badge.dart';

/// Workspace membership card focused on the member's identity and role.
class MembershipCard extends StatelessWidget {
  const MembershipCard({
    super.key,
    required this.member,
    required this.onDetails,
    required this.actions,
  });

  final WorkspaceMemberEntity member;
  final VoidCallback onDetails;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final status = EnumPresentationRegistry.resolveMembershipStatus(
      member.status,
      serverLabel: member.statusLabel,
    );
    final role = EnumPresentationRegistry.resolveRoleKey(
      member.typedRoleKey,
      serverLabel: member.role?.roleName ?? member.displayRoleName,
    );

    return CustomExecutiveCard(
      onTap: onDetails,
      header: ExecutiveCardHeader(
        leading: CustomAvatarBadge(
          imageUrl: member.user?.profilePictureUrl,
          initials: TextFormatter.avatarInitials(
            member.displayFullName,
            maxChars: 2,
            fallback: 'نت',
          ),
          size: AvatarBadgeSize.md,
          hasPulse: false,
          borderRadius: BorderRadius.circular(26.r),
        ),
        title: Text(
          member.displayFullName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        subtitle: CustomChip.fromPresentation(role, isCompact: true),
        metadata: [
          ExecutiveCardMetadata(
            icon: Icons.phone_outlined,
            child: Text(
              member.displayPhoneNumber,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ExecutiveCardMetadata(
            icon: Icons.calendar_today_rounded,
            child: Text(member.formattedJoinedDate),
          ),
        ],
        badges: [
          CustomStatusBadge.fromPresentation(status, isCompact: true),
          if (member.isOwner)
            const CustomStatusBadge(
              label: 'مالك مساحة العمل',
              tone: SemanticTone.primary,
              icon: Icons.workspace_premium_rounded,
              isCompact: true,
            ),
        ],
        accentColor: status.tone.color(context),
      ),
      footer: actions,
    );
  }
}
