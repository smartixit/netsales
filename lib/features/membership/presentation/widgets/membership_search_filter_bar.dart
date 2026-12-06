import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/enums/membership_status.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/membership/presentation/controllers/base_memberships_controller.dart';
import 'package:netsales/widgets/inputs/custom_search_filter_bar.dart';
import 'package:netsales/widgets/inputs/custom_search_filter_option.dart';

/// شريط البحث والتصفية الموحد للعضويات.
class MembershipSearchFilterBar extends StatelessWidget {
  const MembershipSearchFilterBar({super.key, required this.controller});

  final BaseMembershipsController controller;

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

    return Obx(
      () {
        final kpiCards = [
          CustomKpiCardData(
            label: controller.hasServerSummary ? 'الكل' : 'الكل (المحمّل)',
            count: controller.totalMembersCount,
            icon: Icons.people_alt_rounded,
            accentColor: colors.primary,
            statusKey: null,
          ),
          CustomKpiCardData(
            label: controller.hasServerSummary ? active.label : '${active.label} (المحمّل)',
            count: controller.activeMembersCount,
            icon: active.icon ?? Icons.check_circle_rounded,
            accentColor: active.tone.color(context),
            statusKey: MembershipStatus.active.wireValue,
          ),
          CustomKpiCardData(
            label: controller.hasServerSummary ? suspended.label : '${suspended.label} (المحمّل)',
            count: controller.suspendedMembersCount,
            icon: suspended.icon ?? Icons.pause_circle_outline_rounded,
            accentColor: suspended.tone.color(context),
            statusKey: MembershipStatus.suspended.wireValue,
          ),
          CustomKpiCardData(
            label: controller.hasServerSummary ? invited.label : '${invited.label} (المحمّل)',
            count: controller.invitedMembersCount,
            icon: invited.icon ?? Icons.hourglass_top_rounded,
            accentColor: invited.tone.color(context),
            statusKey: MembershipStatus.invited.wireValue,
          ),
        ];

        return CustomSearchFilterBar<String?>(
          kpiCards: kpiCards,
          isKpiLoading:
              controller.isLoading.value && controller.members.isEmpty,
          selectedKpiKey: controller.statusFilter.value,
          onKpiSelected: controller.setStatusFilter,
          searchController: controller.searchController,
          searchQuery: controller.searchQuery.value,
          searchHint: controller.searchHint,
          selectedFilter: controller.statusFilter.value,
          filterOptions: [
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
                icon: EnumPresentationRegistry.resolveMembershipStatus(status).icon ??
                    Icons.label_outline_rounded,
              ),
          ],
          onFilterChanged: controller.setStatusFilter,
          onClearSearch: controller.searchController.clear,
        );
      },
    );
  }
}
