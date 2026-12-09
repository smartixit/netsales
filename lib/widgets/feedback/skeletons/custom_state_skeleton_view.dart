import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/widgets/feedback/custom_skeleton.dart';
import 'package:netsales/widgets/feedback/custom_skeleton_shimmer.dart';
import 'package:netsales/widgets/feedback/skeletons/custom_state_skeleton.dart';

/// Selects a content-specific preset and its responsive arrangement.
///
/// The renderer arranges the layout; one shimmer wraps the complete composition.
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
          CustomStateSkeletonLayout.list => _buildList(),
          CustomStateSkeletonLayout.cards => _buildResponsiveCollection(
            CustomSkeletonVariant.contentCard,
          ),
          CustomStateSkeletonLayout.grid => _buildResponsiveCollection(
            CustomSkeletonVariant.metricCard,
          ),
          CustomStateSkeletonLayout.detail => CustomSkeleton.detail(
            items: recipe.itemCount,
            lines: recipe.lineCount,
          ),
          CustomStateSkeletonLayout.text => CustomSkeleton.paragraph(
            lines: recipe.lineCount,
          ),
        };

    return CustomSkeletonShimmer(child: content);
  }

  Widget _buildList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        recipe.itemCount,
        (index) => Padding(
          padding: EdgeInsets.only(
            bottom: index == recipe.itemCount - 1 ? 0 : recipe.spacing.h,
          ),
          child: switch (recipe.itemVariant) {
            CustomStateSkeletonItemVariant.executiveTransaction =>
              const CustomSkeleton.transactionCard(),
            CustomStateSkeletonItemVariant.listItem => CustomSkeleton.listItem(
              height: recipe.cardHeight.h,
              lines: recipe.lineCount,
              hasAvatar: recipe.hasLeading,
              hasTrailing: recipe.hasTrailing,
              showSurface: recipe.showCardSurface,
            ),
          },
        ),
      ),
    );
  }

  Widget _buildResponsiveCollection(CustomSkeletonVariant variant) {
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
        final itemWidth = (availableWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: List.generate(recipe.itemCount, (_) {
            return switch (variant) {
              CustomSkeletonVariant.contentCard => CustomSkeleton.contentCard(
                width: itemWidth,
                height: recipe.cardHeight.h,
              ),
              _ => CustomSkeleton.metricCard(
                width: itemWidth,
                height: recipe.cardHeight.h,
              ),
            };
          }),
        );
      },
    );
  }
}
