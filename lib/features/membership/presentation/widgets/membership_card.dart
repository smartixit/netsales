import 'package:flutter/material.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/features/membership/domain/entities/workspace_member_entity.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/cards/custom_executive_card.dart';
import 'package:netsales/widgets/cards/executive_card_header.dart';
import 'package:netsales/widgets/cards/executive_metrics_strip.dart';
import 'package:netsales/widgets/cards/models/executive_card_metric_data.dart';

/// Workspace membership card composed from shared executive card primitives.
class MembershipCard extends StatelessWidget {
  const MembershipCard({
    super.key,
    required this.member,
    required this.onDetails,
    this.isNetworkView = false,
    this.isExpanded = false,
    this.onToggleExpand,
    required this.actions,
  });

  final WorkspaceMemberEntity member;
  final VoidCallback onDetails;
  final bool isNetworkView;
  final bool isExpanded;
  final VoidCallback? onToggleExpand;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final status = EnumPresentationRegistry.resolveMembershipStatus(
      member.status,
      serverLabel: member.statusLabel,
    );
    final role = EnumPresentationRegistry.resolveRoleKey(
      member.typedRoleKey,
      serverLabel: member.displayRoleName,
    );

    return CustomExecutiveCard(
      onTap: onDetails,
      header: ExecutiveCardHeader(
        title: Text(
          member.displayFullName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        subtitle: ExecutiveCardIdentity(
          name: member.displayRoleName,
          imageUrl: member.user?.profilePictureUrl,
          verified: member.isOwner,
          details: [
            Text(
              member.displayPhoneNumber,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        metadata: [
          ExecutiveCardMetadata(
            icon: Icons.calendar_today_rounded,
            child: Text(member.formattedJoinedDate),
          ),
        ],
        badges: [
          CustomStatusBadge.fromPresentation(status),
          CustomStatusBadge.fromPresentation(role),
        ],
        accentColor: status.tone.color(context),
      ),
      content: ExecutiveMetricsStrip(
        metrics: [
          ExecutiveCardMetricData(label: 'الدور الوظيفي', value: member.displayRoleName),
          ExecutiveCardMetricData(label: 'رقم الهاتف', value: member.displayPhoneNumber),
          ExecutiveCardMetricData(
            label: 'حالة العضوية',
            value: status.label,
            isEmphasized: true,
            textColor: status.tone.color(context),
          ),
        ],
      ),
      footer: actions,
    );
  }
}
