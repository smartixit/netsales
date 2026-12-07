import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/enums/membership_status.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/features/membership/presentation/controllers/base_memberships_controller.dart';
import 'package:netsales/widgets/inputs/custom_search_filter_bar.dart';

/// Search and server-side status filters for the membership directory.
class MembershipSearchFilterBar extends StatelessWidget {
  const MembershipSearchFilterBar({super.key, required this.controller});

  final BaseMembershipsController controller;

  @override
  Widget build(BuildContext context) {
    final filterOptions = [
      const CustomSearchFilterOption<String?>(
        label: 'جميع الحالات',
        value: null,
        icon: Icons.all_inbox_rounded,
      ),
      for (final status in MembershipStatus.values.where(
        (status) => status != MembershipStatus.unknown,
      ))
        CustomSearchFilterOption<String?>(
          label: EnumPresentationRegistry.resolveMembershipStatus(status).label,
          value: status.wireValue,
          icon:
              EnumPresentationRegistry.resolveMembershipStatus(status).icon ??
              Icons.label_outline_rounded,
        ),
    ];

    return Obx(
      () => CustomSearchFilterBar<String?>(
        searchController: controller.searchController,
        searchQuery: controller.searchQuery.value,
        searchHint: controller.searchHint,
        filterOptions: filterOptions,
        selectedFilter: controller.statusFilter.value,
        filterDisplayMode: SearchFilterDisplayMode.inlineChips,
        hasActiveFilters:
            controller.statusFilter.value != null ||
            controller.searchQuery.value.trim().isNotEmpty,
        onFilterChanged: controller.setStatusFilter,
        onClearSearch: controller.searchController.clear,
        onClearAll: controller.resetFilters,
      ),
    );
  }
}
