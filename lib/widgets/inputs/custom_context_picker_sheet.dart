import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/inputs/custom_context_option.dart';
import 'package:netsales/widgets/inputs/custom_context_option_tile.dart';
import 'package:netsales/widgets/inputs/custom_search_field.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

/// Searchable, virtualized picker for large context lists.
///
/// The source list is already authorized and loaded by its feature controller.
/// This component only filters that in-memory snapshot and returns the chosen
/// option; fetching and authorization remain outside the design-system widget.
class CustomContextPickerSheet {
  const CustomContextPickerSheet._();

  static Future<void> show({
    required String title,
    required String subtitle,
    required IconData leadingIcon,
    required Color accent,
    required List<CustomContextOption> options,
  }) async {
    if (options.isEmpty) return;

    final controller = _CustomContextPickerController(options);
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
        ),
      );
      selected?.onTap();
    } finally {
      controller.disposePicker();
    }
  }
}

class _CustomContextPickerController extends GetxController {
  _CustomContextPickerController(this.options);

  final List<CustomContextOption> options;
  final searchController = TextEditingController();
  final query = ''.obs;

  List<CustomContextOption> get filteredOptions {
    final normalized = query.value.trim().toLowerCase();
    if (normalized.isEmpty) return options;

    return options.where((option) {
      return option.name.toLowerCase().contains(normalized) ||
          option.detail.toLowerCase().contains(normalized);
    }).toList(growable: false);
  }

  void updateQuery(String value) => query.value = value;

  void clearQuery() {
    searchController.clear();
    query.value = '';
  }

  void disposePicker() => searchController.dispose();
}

class _CustomContextPickerBody extends StatelessWidget {
  const _CustomContextPickerBody({
    required this.controller,
    required this.accent,
  });

  final _CustomContextPickerController controller;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      height: 440.h,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomSearchField(
            controller: controller.searchController,
            hintText: 'ابحث بالاسم أو التفاصيل...',
            searchQuery: controller.query.value,
            onChanged: controller.updateQuery,
            onClear: controller.clearQuery,
            autofocus: false,
          ),
          AppSpacing.vSm,
          Expanded(
            child: Obx(() {
              final options = controller.filteredOptions;
              if (options.isEmpty) {
                return const CustomEmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'لا توجد نتائج مطابقة',
                  subtitle: 'جرّب البحث بكلمات مختلفة.',
                );
              }

              return ListView.builder(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: options.length,
                itemBuilder: (context, index) {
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
              );
            }),
          ),
          Obx(() {
            final count = controller.filteredOptions.length;
            return Padding(
              padding: EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                '$count خيار',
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
