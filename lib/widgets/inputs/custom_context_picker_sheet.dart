import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/inputs/custom_context_option.dart';
import 'package:netsales/widgets/inputs/custom_context_option_tile.dart';
import 'package:netsales/widgets/inputs/custom_search_field.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

/// Shared searchable picker. The owning feature controller supplies authorized
/// results and owns debounce, pagination, request ordering and error handling.
class CustomContextPickerSheet {
  const CustomContextPickerSheet._();

  static const int inlineOptionLimit = 5;

  static bool shouldUsePicker({
    required int optionCount,
    bool hasMore = false,
    bool forcePicker = false,
  }) {
    return optionCount > inlineOptionLimit || hasMore || forcePicker;
  }

  static Future<void> show({
    required String title,
    required String subtitle,
    required IconData leadingIcon,
    required Color accent,
    required List<CustomContextOption> Function() optionsBuilder,
    required ValueChanged<String> onSearchChanged,
    required RxBool hasMore,
    required RxBool isLoading,
    required RxBool isLoadingMore,
    required VoidCallback onLoadMore,
    bool filterLocally = false,
    String initialQuery = '',
    String? Function()? errorMessageBuilder,
    VoidCallback? onRetry,
  }) async {
    final controller = _CustomContextPickerController(
      onSearchChanged,
      initialQuery: initialQuery,
    );
    try {
      final selected = await CustomBottomSheet.show<CustomContextOption>(
        title: title,
        subtitle: subtitle,
        leadingIcon: leadingIcon,
        maxHeightFactor: .88,
        scrollable: true,
        child: _CustomContextPickerBody(
          controller: controller,
          accent: accent,
          optionsBuilder: optionsBuilder,
          hasMore: hasMore,
          isLoading: isLoading,
          isLoadingMore: isLoadingMore,
          onLoadMore: onLoadMore,
          filterLocally: filterLocally,
          errorMessageBuilder: errorMessageBuilder,
          onRetry: onRetry,
        ),
      );
      selected?.onTap();
    } finally {
      controller.disposePicker();
    }
  }
}

class _CustomContextPickerController extends GetxController {
  _CustomContextPickerController(
    this.onSearchChanged, {
    required String initialQuery,
  }) : query = initialQuery.obs {
    searchController.text = initialQuery;
  }

  final ValueChanged<String> onSearchChanged;
  final searchController = TextEditingController();
  final RxString query;

  void updateQuery(String value) {
    query.value = value;
    onSearchChanged(value);
  }

  void clearQuery() {
    searchController.clear();
    updateQuery('');
  }

  void disposePicker() => searchController.dispose();
}

class _CustomContextPickerBody extends StatelessWidget {
  const _CustomContextPickerBody({
    required this.controller,
    required this.accent,
    required this.optionsBuilder,
    required this.hasMore,
    required this.isLoading,
    required this.isLoadingMore,
    required this.onLoadMore,
    required this.filterLocally,
    required this.errorMessageBuilder,
    required this.onRetry,
  });

  final _CustomContextPickerController controller;
  final Color accent;
  final List<CustomContextOption> Function() optionsBuilder;
  final RxBool hasMore;
  final RxBool isLoading;
  final RxBool isLoadingMore;
  final VoidCallback onLoadMore;
  final bool filterLocally;
  final String? Function()? errorMessageBuilder;
  final VoidCallback? onRetry;

  List<CustomContextOption> get _visibleOptions {
    final sourceOptions = optionsBuilder();
    final normalizedQuery = controller.query.value.trim().toLowerCase();
    if (!filterLocally || normalizedQuery.isEmpty) return sourceOptions;
    return sourceOptions
        .where(
          (option) =>
              option.name.toLowerCase().contains(normalizedQuery) ||
              option.detail.toLowerCase().contains(normalizedQuery),
        )
        .toList(growable: false);
  }

  bool _handleScroll(ScrollNotification notification) {
    if (notification.metrics.extentAfter < 220 &&
        hasMore.value &&
        !isLoadingMore.value) {
      onLoadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      height: 440.h,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(
            () => CustomSearchField(
              controller: controller.searchController,
              hintText: 'ابحث بالاسم أو التفاصيل...',
              searchQuery: controller.query.value,
              onChanged: controller.updateQuery,
              onClear: controller.clearQuery,
              autofocus: false,
            ),
          ),
          AppSpacing.vSm,
          if (errorMessageBuilder != null)
            Obx(() {
              final message = errorMessageBuilder!();
              if (message == null || message.isEmpty) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      message,
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.error,
                      ),
                    ),
                    if (onRetry != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: CustomButton.text(
                          text: 'إعادة المحاولة',
                          onPressed: onRetry,
                        ),
                      ),
                  ],
                ),
              );
            }),
          Expanded(
            child: Obx(() {
              final options = _visibleOptions;
              if (options.isEmpty && isLoading.value) {
                return const CustomStateView.loading(
                  presentation: CustomStatePresentation.skeletonOnly,
                  skeleton: CustomStateSkeleton(
                    layout: CustomStateSkeletonLayout.list,
                    itemCount: 4,
                    cardHeight: 64,
                    maxColumns: 1,
                  ),
                );
              }
              if (options.isEmpty) {
                return const CustomEmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'لا توجد نتائج مطابقة',
                  subtitle: 'جرّب البحث بكلمات مختلفة.',
                );
              }

              return NotificationListener<ScrollNotification>(
                onNotification: _handleScroll,
                child: ListView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: options.length + (isLoadingMore.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= options.length) {
                      return const CustomStateView.loading(
                        presentation: CustomStatePresentation.skeletonOnly,
                        skeleton: CustomStateSkeleton(
                          layout: CustomStateSkeletonLayout.list,
                          itemCount: 1,
                          cardHeight: 58,
                          maxColumns: 1,
                        ),
                      );
                    }
                    final option = options[index];
                    return CustomContextOptionTile(
                      option: CustomContextOption(
                        id: option.id,
                        name: option.name,
                        detail: option.detail,
                        logoUrl: option.logoUrl,
                        initial: option.initial,
                        selected: option.selected,
                        onTap: () => Get.back<CustomContextOption>(
                          result: option,
                        ),
                      ),
                      accent: accent,
                    );
                  },
                ),
              );
            }),
          ),
          Obx(() {
            final count = _visibleOptions.length;
            final loading = isLoadingMore.value;
            final more = hasMore.value;
            return Padding(
              padding: EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                loading
                    ? 'جارٍ تحميل المزيد...'
                    : more
                        ? '$count خيار • مرّر لتحميل المزيد'
                        : '$count خيار',
                textAlign: TextAlign.center,
                style: AppTypography.labelSmall.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
