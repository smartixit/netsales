import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/widgets/feedback/custom_skeleton.dart';
import 'package:netsales/widgets/feedback/custom_skeleton_shimmer.dart';
import 'package:netsales/widgets/feedback/skeletons/custom_state_skeleton.dart';

/// Arranges primitive placeholders into generic list, card, grid and detail states.
///
/// Feature-specific composites are supplied through [builder] rather than
/// encoded as additional variants in the shared shape component.
class CustomStateSkeletonView extends StatelessWidget {
  const CustomStateSkeletonView({
    super.key,
    required this.recipe,
    this.builder,
  });

  final CustomStateSkeleton recipe;
  final WidgetBuilder? builder;

  @override
  Widget build(BuildContext context) {
    final content =
        builder?.call(context) ??
        switch (recipe.layout) {
          CustomStateSkeletonLayout.list => _buildList(context),
          CustomStateSkeletonLayout.cards => _buildResponsiveCollection(
            context,
            (width) => _buildContentCard(context, width),
          ),
          CustomStateSkeletonLayout.grid => _buildResponsiveCollection(
            context,
            (width) => CustomSkeleton.metricCard(
              width: width,
              height: recipe.cardHeight.h,
            ),
          ),
          CustomStateSkeletonLayout.detail => _buildDetail(context),
          CustomStateSkeletonLayout.text => _buildText(),
        };

    return CustomSkeletonShimmer(child: content);
  }

  Widget _buildList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        recipe.itemCount,
        (index) => Padding(
          padding: EdgeInsets.only(
            bottom: index == recipe.itemCount - 1 ? 0 : recipe.spacing.h,
          ),
          child: _buildListItem(context),
        ),
      ),
    );
  }

  Widget _buildListItem(BuildContext context) {
    final colors = AppColors.of(context);
    final content = Row(
      children: [
        if (recipe.hasLeading) ...[
          CustomSkeleton.avatar(diameter: 42.r),
          AppSpacing.hSm,
        ],
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: List.generate(recipe.lineCount, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == recipe.lineCount - 1 ? 0 : 8.h,
                ),
                child: index == 0
                    ? const CustomSkeleton.title(height: 12)
                    : const CustomSkeleton.value(height: 9),
              );
            }),
          ),
        ),
        if (recipe.hasTrailing) ...[
          AppSpacing.hSm,
          CustomSkeleton.pill(width: 46.w, height: 18.h),
        ],
      ],
    );

    return SizedBox(
      width: double.infinity,
      height: recipe.cardHeight.h,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: recipe.showCardSurface
              ? colors.surfaceContainerLow
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.card.r),
          border: recipe.showCardSurface
              ? Border.all(color: colors.outlineVariant.withValues(alpha: .30))
              : null,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: recipe.hasLeading ? AppSpacing.md : AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          child: content,
        ),
      ),
    );
  }

  Widget _buildResponsiveCollection(
    BuildContext context,
    Widget Function(double width) itemBuilder,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : recipe.minItemWidth.w * recipe.maxColumns;
        final spacing = recipe.spacing.w;
        final minWidth = recipe.minItemWidth.w;
        final columns = ((availableWidth + spacing) / (minWidth + spacing))
            .floor()
            .clamp(1, recipe.maxColumns)
            .toInt();
        final itemWidth =
            (availableWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: List.generate(
            recipe.itemCount,
            (_) => itemBuilder(itemWidth),
          ),
        );
      },
    );
  }

  Widget _buildContentCard(BuildContext context, double width) {
    final colors = AppColors.of(context);

    return SizedBox(
      width: width,
      height: recipe.cardHeight.h,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.card.r),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: .24),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CustomSkeleton(
                  width: double.infinity,
                  shape: CustomSkeletonShape.rounded,
                ),
              ),
              SizedBox(height: 10.h),
              CustomSkeleton.title(width: width * .72, height: 11.h),
              SizedBox(height: 7.h),
              CustomSkeleton.line(width: width * .46, height: 8.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetail(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const CustomSkeleton.title(height: 20),
        SizedBox(height: AppSpacing.md),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppRadius.card.r),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: .24),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                CustomSkeleton.logo(size: 42.r),
                AppSpacing.hSm,
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomSkeleton.title(height: 13),
                      SizedBox(height: 8),
                      CustomSkeleton.value(height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        ...List.generate(
          recipe.itemCount,
          (index) => Padding(
            padding: EdgeInsets.only(
              bottom: index == recipe.itemCount - 1 ? 0 : recipe.spacing.h,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppRadius.card.r),
                border: Border.all(
                  color: colors.outlineVariant.withValues(alpha: .24),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CustomSkeleton.title(height: 12),
                          SizedBox(height: 7.h),
                          const CustomSkeleton.value(height: 9),
                        ],
                      ),
                    ),
                    CustomSkeleton.value(width: 64.w, height: 16.h),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        recipe.lineCount,
        (index) => Padding(
          padding: EdgeInsets.only(
            bottom: index == recipe.lineCount - 1 ? 0 : recipe.spacing.h,
          ),
          child: index == 0
              ? const CustomSkeleton.title(height: 12)
              : const CustomSkeleton.value(height: 9),
        ),
      ),
    );
  }
}
