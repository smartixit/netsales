import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_cursor_page_state.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/lists/custom_collection_filter_bar.dart';
import 'package:netsales/widgets/lists/custom_collection_filter_state.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/inputs/custom_dropdown.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/lists/custom_cursor_load_more.dart';

/// Shared, cursor-paginated collection surface for Billing feature sections.
class BillingCursorCollectionSection extends StatelessWidget {
  const BillingCursorCollectionSection({
    required this.title,
    required this.emptyTitle,
    required this.page,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.loadMoreLabel,
    this.filterState,
    this.statusOptions = const [],
    this.onSearchChanged,
    this.onStatusChanged,
    this.onRefresh,
    this.searchHint,
    super.key,
  });

  final String title;
  final String emptyTitle;
  final BillingCursorPageState page;
  final Widget Function(Map<String, dynamic> row) itemBuilder;
  final VoidCallback onLoadMore;
  final String loadMoreLabel;
  final CustomCollectionFilterState? filterState;
  final List<DropdownItem<String>> statusOptions;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String?>? onStatusChanged;
  final VoidCallback? onRefresh;
  final String? searchHint;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              top: AppSpacing.md,
              bottom: AppSpacing.sm,
              start: AppSpacing.xs,
              end: AppSpacing.xs,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(title, style: AppTypography.titleMedium),
                ),
                if (page.items.isNotEmpty)
                  Text(
                    '\${page.items.length}\${page.hasMore ? '+' : ''} سجل',
                    style: AppTypography.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (filterState != null && onSearchChanged != null)
            CustomSurfaceCard(
              padding: EdgeInsets.all(AppSpacing.sm),
              backgroundColor: colors.surfaceContainerLow,
              borderColor: colors.outlineVariant.withValues(alpha: 0.65),
              child: CustomCollectionFilterBar(
                state: filterState!,
                searchLabel: 'بحث',
                searchHint: searchHint ?? 'ابحث في $title',
                onSearchChanged: onSearchChanged!,
                statusOptions: statusOptions,
                onStatusChanged: onStatusChanged,
              ),
            ),
          if (page.firstPageError.value != null) ...[
            AppSpacing.vSm,
            CustomErrorState.compact(
              title: 'تعذر تحميل $title',
              subtitle: page.firstPageError.value,
              onRetry: onRefresh,
            ),
          ],
          if (page.items.isEmpty && page.isLoadingFirstPage.value)
            const CustomStateView.loading(
              presentation: CustomStatePresentation.skeletonOnly,
              skeleton: CustomStateSkeleton(
                layout: CustomStateSkeletonLayout.list,
                itemCount: 2,
                cardHeight: 112,
              ),
            )
          else if (page.items.isEmpty && page.firstPageError.value == null)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: CustomEmptyState.compact(title: emptyTitle),
            )
          else
            for (final row in page.items)
              Padding(
                padding: EdgeInsets.only(top: AppSpacing.sm),
                child: itemBuilder(row),
              ),
          AppSpacing.vXs,
          CustomCursorLoadMore(
            hasMore: page.hasMore,
            isLoading: page.isLoadingMore.value,
            error: page.loadMoreError.value,
            onPressed: onLoadMore,
            label: loadMoreLabel,
          ),
          AppSpacing.vXs,
        ],
      ),
    );
  }
}
