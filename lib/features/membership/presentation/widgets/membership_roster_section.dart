import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/membership/domain/entities/workspace_member_entity.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_card.dart';

/// Lazy, visually continuous member roster within the membership scroll view.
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

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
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
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final member = members[index];
              final isFirst = index == 0;
              final isLast = index == members.length - 1;
              return Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: BorderDirectional(
                    start: BorderSide(
                      color: colors.outlineVariant.withValues(alpha: .42),
                    ),
                    end: BorderSide(
                      color: colors.outlineVariant.withValues(alpha: .42),
                    ),
                    top: isFirst
                        ? BorderSide(
                            color: colors.outlineVariant.withValues(alpha: .42),
                          )
                        : BorderSide.none,
                    bottom: BorderSide(
                      color: colors.outlineVariant.withValues(alpha: .42),
                    ),
                  ),
                  borderRadius: BorderRadius.vertical(
                    top: isFirst ? Radius.circular(18.r) : Radius.zero,
                    bottom: isLast ? Radius.circular(18.r) : Radius.zero,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: MembershipCard(
                  key: ValueKey<String>('workspace-member-${member.id}'),
                  member: member,
                  onTap: () => onMemberTap(member),
                  actions: actionsBuilder(member),
                ),
              );
            },
            childCount: members.length,
          ),
        ),
      ],
    );
  }
}
