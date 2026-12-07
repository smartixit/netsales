import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/membership/domain/entities/workspace_member_entity.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_card.dart';

/// One continuous roster surface that keeps member identity in a compact rhythm.
class MembershipRosterSection extends StatelessWidget {
  const MembershipRosterSection({
    super.key,
    required this.members,
    required this.totalCount,
    required this.hasServerSummary,
    required this.onMemberTap,
    required this.actionsBuilder,
  });

  final List<WorkspaceMemberEntity> members;
  final int totalCount;
  final bool hasServerSummary;
  final ValueChanged<WorkspaceMemberEntity> onMemberTap;
  final Widget Function(WorkspaceMemberEntity member) actionsBuilder;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final countLabel = hasServerSummary
        ? '$totalCount عضو'
        : '${members.length} عضو محمّل';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.xs),
          child: Row(
            children: [
              Text(
                'الأعضاء',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                countLabel,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(18.r),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: .42),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var index = 0; index < members.length; index++) ...[
                  if (index > 0)
                    Divider(
                      height: 1,
                      thickness: .7,
                      indent: 14.r,
                      endIndent: 14.r,
                      color: colors.outlineVariant.withValues(alpha: .55),
                    ),
                  MembershipCard(
                    key: ValueKey<String>('workspace-member-${members[index].id}'),
                    member: members[index],
                    onTap: () => onMemberTap(members[index]),
                    actions: actionsBuilder(members[index]),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
