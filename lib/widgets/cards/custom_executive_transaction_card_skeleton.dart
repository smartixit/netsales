import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/widgets/cards/custom_executive_card.dart';
import 'package:netsales/widgets/cards/executive_card_header.dart';
import 'package:netsales/widgets/feedback/custom_skeleton.dart';

/// Loading counterpart for the shared executive transaction card.
///
/// One instance renders a compact list of cards. The enclosing
/// CustomStateSkeletonView owns one shimmer sweep for the full composition.
class CustomExecutiveTransactionCardSkeleton extends StatelessWidget {
  const CustomExecutiveTransactionCardSkeleton({
    super.key,
    this.itemCount = 3,
    this.spacing = 12,
  }) : assert(itemCount > 0),
       assert(spacing >= 0);

  final int itemCount;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        itemCount,
        (index) => Padding(
          padding: EdgeInsets.only(
            bottom: index == itemCount - 1 ? 0 : spacing.h,
          ),
          child: const _ExecutiveTransactionCardSkeletonItem(),
        ),
      ),
    );
  }
}

class _ExecutiveTransactionCardSkeletonItem extends StatelessWidget {
  const _ExecutiveTransactionCardSkeletonItem();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return CustomExecutiveCard(
      header: ExecutiveCardHeader(
        leading: CustomSkeleton.logo(size: 44.r),
        title: ExecutiveCardTitle(
          child: CustomSkeleton.title(width: 112.w, height: 14.h),
          trailing: CustomSkeleton.pill(width: 56.w, height: 18.h),
        ),
        subtitle: Row(
          children: [
            CustomSkeleton.avatar(diameter: 23.r),
            AppSpacing.hXs,
            CustomSkeleton.line(width: 104.w, height: 9.h),
          ],
        ),
        metadata: [
          ExecutiveCardMetadata(
            icon: Icons.schedule_rounded,
            child: CustomSkeleton.line(width: 68.w, height: 8.h),
          ),
        ],
        badges: [
          CustomSkeleton.pill(width: 66.w, height: 18.h),
          CustomSkeleton.pill(width: 76.w, height: 18.h),
        ],
        accentColor: colors.primary,
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow.withValues(alpha: .5),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: .5),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 12.r,
                vertical: 10.r,
              ),
              child: Row(
                children: [
                  for (var index = 0; index < 3; index++) ...[
                    if (index > 0) AppSpacing.hXxs,
                    CustomSkeleton(
                      width: 4.r,
                      height: 28.r,
                      shape: CustomSkeletonShape.pill,
                    ),
                  ],
                  AppSpacing.hSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomSkeleton.title(width: 118.w, height: 12.h),
                        AppSpacing.vXxs,
                        CustomSkeleton.line(width: 142.w, height: 8.h),
                      ],
                    ),
                  ),
                  CustomSkeleton(
                    width: 12.r,
                    height: 12.r,
                    shape: CustomSkeletonShape.rounded,
                  ),
                ],
              ),
            ),
          ),
          AppSpacing.vSm,
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow.withValues(alpha: .35),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: .4),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 10.r,
                vertical: 10.r,
              ),
              child: Row(
                children: [
                  for (var index = 0; index < 3; index++) ...[
                    if (index > 0)
                      Container(
                        width: 1,
                        height: 28.r,
                        margin: EdgeInsets.symmetric(horizontal: 6.r),
                        color: colors.outlineVariant.withValues(alpha: .4),
                      ),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CustomSkeleton.line(width: 42.w, height: 8.h),
                          AppSpacing.vXxs,
                          CustomSkeleton.value(width: 52.w, height: 14.h),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CustomSkeleton.pill(width: 64.w, height: 30.h),
          SizedBox(width: AppSpacing.xs),
          CustomSkeleton.pill(width: 82.w, height: 30.h),
        ],
      ),
    );
  }
}
