import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/enums/membership_status.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/widgets/feedback/custom_skeleton_shimmer.dart';

/// A restrained, read-only summary strip for the current membership directory.
class MembershipSummaryStrip extends StatelessWidget {
  const MembershipSummaryStrip({
    super.key,
    required this.totalCount,
    required this.activeCount,
    required this.suspendedCount,
    required this.invitedCount,
    required this.hasServerSummary,
    required this.isLoading,
  });

  final int totalCount;
  final int activeCount;
  final int suspendedCount;
  final int invitedCount;
  final bool hasServerSummary;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final active = EnumPresentationRegistry.resolveMembershipStatus(
      MembershipStatus.active,
    );
    final suspended = EnumPresentationRegistry.resolveMembershipStatus(
      MembershipStatus.suspended,
    );
    final invited = EnumPresentationRegistry.resolveMembershipStatus(
      MembershipStatus.invited,
    );
    final metrics = <({String label, int count, Color color})>[
      (
        label: hasServerSummary ? 'الإجمالي' : 'المحمّل',
        count: totalCount,
        color: colors.primary,
      ),
      (
        label: active.label,
        count: activeCount,
        color: active.tone.color(context),
      ),
      (
        label: suspended.label,
        count: suspendedCount,
        color: suspended.tone.color(context),
      ),
      (
        label: invited.label,
        count: invitedCount,
        color: invited.tone.color(context),
      ),
    ];

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: AppSpacing.md),
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 10.r),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: .42)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (var index = 0; index < metrics.length; index++) ...[
                if (index > 0)
                  Container(
                    width: 1,
                    height: 34.r,
                    color: colors.outlineVariant.withValues(alpha: .55),
                  ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3.r),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isLoading)
                          CustomSkeletonShimmer(
                            child: Container(
                              width: 28.r,
                              height: 19.r,
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(5.r),
                              ),
                            ),
                          )
                        else
                          Text(
                            '${metrics[index].count}',
                            maxLines: 1,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: metrics[index].color,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
                        SizedBox(height: 2.r),
                        Text(
                          metrics[index].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (!hasServerSummary && !isLoading) ...[
            SizedBox(height: AppSpacing.xs),
            Text(
              'الأعداد تخص السجلات المحمّلة في الصفحة الحالية',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
