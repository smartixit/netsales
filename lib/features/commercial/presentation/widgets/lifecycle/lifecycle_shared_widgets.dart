import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_agreement_entity.dart';
import 'package:netsales/features/commercial/presentation/flows/network_pos_lifecycle_presentation_coordinator.dart';
import 'package:netsales/widgets/badges/custom_chip.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/skeletons/custom_state_skeleton_view.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';

class LifecycleTabScrollWrapper extends StatelessWidget {
  const LifecycleTabScrollWrapper({
    super.key,
    required this.children,
    this.onRefresh,
  });

  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xxl,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ],
    );

    if (onRefresh == null) return list;
    return RefreshIndicator(onRefresh: onRefresh!, child: list);
  }
}

class LifecycleSectionHeading extends StatelessWidget {
  const LifecycleSectionHeading({
    super.key,
    required this.title,
    required this.icon,
    this.count,
  });

  final String title;
  final IconData icon;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, size: 17, color: colors.primary),
        ),
        AppSpacing.hSm,
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
            ),
          ),
        ),
        if (count != null)
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xxs,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(
              '$count',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class LifecycleAsyncCollectionSection extends StatelessWidget {
  const LifecycleAsyncCollectionSection({
    super.key,
    required this.isLoading,
    required this.isEmpty,
    required this.errorMessage,
    required this.errorTitle,
    required this.onRetry,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.emptyIcon,
    required this.itemWidgets,
    this.skeletonCount = 3,
    this.skeletonHeight = 96,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.onLoadMore,
    this.loadMoreLabel = 'تحميل المزيد',
  });

  final bool isLoading;
  final bool isEmpty;
  final String? errorMessage;
  final String errorTitle;
  final VoidCallback onRetry;
  final String emptyTitle;
  final String emptySubtitle;
  final IconData emptyIcon;
  final List<Widget> itemWidgets;
  final int skeletonCount;
  final double skeletonHeight;
  final bool isLoadingMore;
  final bool hasMore;
  final VoidCallback? onLoadMore;
  final String loadMoreLabel;

  @override
  Widget build(BuildContext context) {
    if (isLoading && isEmpty) {
      return CustomStateSkeletonView(
        recipe: CustomStateSkeleton(
          layout: CustomStateSkeletonLayout.list,
          itemCount: skeletonCount,
          cardHeight: skeletonHeight,
        ),
      );
    }

    if (errorMessage != null && isEmpty) {
      return CustomErrorState(
        title: errorTitle,
        subtitle: errorMessage,
        onRetry: onRetry,
      );
    }

    if (isEmpty) {
      return CustomEmptyState.compact(
        title: emptyTitle,
        subtitle: emptySubtitle,
        icon: emptyIcon,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...itemWidgets,
        if (isLoadingMore)
          CustomStateSkeletonView(
            recipe: CustomStateSkeleton(
              layout: CustomStateSkeletonLayout.list,
              itemCount: 2,
              cardHeight: skeletonHeight,
            ),
          )
        else if (hasMore && onLoadMore != null)
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: CustomButton.secondary(
              text: loadMoreLabel,
              onPressed: onLoadMore,
            ),
          ),
      ],
    );
  }
}

class LifecycleAgreementActionsRow extends StatelessWidget {
  const LifecycleAgreementActionsRow({
    super.key,
    required this.agreement,
    required this.canManage,
    required this.coordinator,
    this.closeSheetFirst = false,
  });

  final NetworkPosAgreementEntity agreement;
  final bool canManage;
  final NetworkPosLifecyclePresentationCoordinator coordinator;
  final bool closeSheetFirst;

  @override
  Widget build(BuildContext context) {
    if (!canManage || (!agreement.isDraft && !agreement.isActive)) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (agreement.isDraft)
          CustomButton.secondary(
            text: 'تعديل المسودة',
            prefix: Icons.edit_outlined,
            onPressed: () {
              if (closeSheetFirst) Navigator.of(context).pop();
              coordinator.openDraftEditor(agreement: agreement);
            },
          ),
        if (agreement.isDraft)
          CustomButton.primary(
            text: 'اعتماد',
            prefix: Icons.verified_outlined,
            onPressed: () {
              if (closeSheetFirst) Navigator.of(context).pop();
              coordinator.activate(agreement);
            },
          ),
        if (agreement.isActive)
          CustomButton.secondary(
            text: 'إنهاء',
            prefix: Icons.stop_circle_outlined,
            onPressed: () {
              if (closeSheetFirst) Navigator.of(context).pop();
              coordinator.terminate(agreement);
            },
          ),
      ],
    );
  }
}

class LifecycleDiscountPercentageChips extends StatelessWidget {
  const LifecycleDiscountPercentageChips({
    super.key,
    required this.cashDiscount,
    required this.creditDiscount,
    this.leadingWidgets = const [],
  });

  final double cashDiscount;
  final double creditDiscount;
  final List<Widget> leadingWidgets;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        ...leadingWidgets,
        CustomChip(
          label: 'خصم نقدي: ${AmountFormatter.formatValue(cashDiscount)}%',
        ),
        CustomChip(
          label: 'خصم آجل: ${AmountFormatter.formatValue(creditDiscount)}%',
        ),
      ],
    );
  }
}
