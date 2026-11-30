import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/commercial/presentation/controllers/base_commercial_directory_controller.dart';
import 'package:netsales/widgets/cards/custom_kpi_card_data.dart';
import 'package:netsales/widgets/inputs/custom_dropdown.dart';
import 'package:netsales/widgets/inputs/custom_search_filter_bar.dart';

/// ترويسة البحث والتصفية لدليل العلاقات التجارية.
class CommercialDirectorySearchFilterHeader extends StatelessWidget {
  const CommercialDirectorySearchFilterHeader({
    super.key,
    required this.controller,
  });

  final BaseCommercialDirectoryController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final active = EnumPresentationRegistry.resolveLinkStatus(true);
    final inactive = EnumPresentationRegistry.resolveLinkStatus(false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Obx(
          () {
            final kpiCards = [
              CustomKpiCardData(
                label: 'الكل',
                count: controller.totalPartnersCount,
                icon: Icons.all_inbox_rounded,
                accentColor: colors.primary,
                statusKey: null,
              ),
              CustomKpiCardData(
                label: active.label,
                count: controller.activePartnersCount,
                icon: active.icon ?? Icons.check_circle_rounded,
                accentColor: active.tone.color(context),
                statusKey: '1',
              ),
              CustomKpiCardData(
                label: inactive.label,
                count: controller.inactivePartnersCount,
                icon: inactive.icon ?? Icons.pause_circle_rounded,
                accentColor: inactive.tone.color(context),
                statusKey: '0',
              ),
            ];

            return CustomSearchFilterBar<String?>(
              kpiCards: kpiCards,
              isKpiLoading:
                  controller.isLoading.value && controller.links.isEmpty,
              selectedKpiKey: controller.statusFilter.value,
              onKpiSelected: controller.setStatusFilter,
              searchController: controller.searchController,
              searchQuery: controller.searchQuery.value,
              searchHint: controller.searchHint,
              selectedFilter: controller.statusFilter.value,
              filterOptions: controller.filterOptions,
              onFilterChanged: controller.setStatusFilter,
              onClearSearch: controller.searchController.clear,
              hasActiveFilters:
                  controller.statusFilter.value != null ||
                  controller.selectedScopeId.value != null ||
                  controller.searchQuery.value.trim().isNotEmpty,
              onClearAll: controller.resetFilters,
            );
          },
        ),
        Obx(() {
          final options = controller.scopeFilterOptions;
          if (options.isEmpty) return const SizedBox.shrink();

          return Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.sm),
            child: CustomDropdown<int>(
              label: controller.scopeFilterLabel,
              searchEnabled: false,
              rxValue: controller.selectedScopeId,
              items: options
                  .map(
                    (option) => DropdownItem<int>(
                      value: option.value!,
                      child: Text(option.label),
                    ),
                  )
                  .toList(growable: false),
              onChanged: controller.onScopeFilterChanged,
            ),
          );
        }),
        SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}
