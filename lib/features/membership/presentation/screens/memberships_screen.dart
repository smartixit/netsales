import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/features/membership/presentation/controllers/base_memberships_controller.dart';
import 'package:netsales/features/membership/presentation/controllers/network_memberships_controller.dart';
import 'package:netsales/features/membership/presentation/controllers/pos_memberships_controller.dart';
import 'package:netsales/features/membership/presentation/flows/membership_presentation_coordinator.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_card_action_bar.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_directory_header.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_roster_section.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_search_filter_bar.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_summary_strip.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';
import 'package:netsales/widgets/layouts/custom_refreshable_page.dart';
import 'package:netsales/widgets/lists/custom_cursor_load_more.dart';

/// Declarative membership directory shared by Network and POS workspaces.
class MembershipsScreen extends GetView<BaseMembershipsController> {
  const MembershipsScreen({
    super.key,
    this.embedded = false,
    this.isNetwork,
    this.controllerTag,
  });

  final bool embedded;
  final bool? isNetwork;
  final String? controllerTag;

  @override
  BaseMembershipsController get controller {
    if (isNetwork == true) {
      return Get.find<NetworkMembershipsController>(tag: controllerTag);
    }
    if (isNetwork == false) {
      return Get.find<PosMembershipsController>(tag: controllerTag);
    }
    return super.controller;
  }

  @override
  Widget build(BuildContext context) {
    final actions = MembershipPresentationCoordinator(controller);
    final content = CustomRefreshablePage.slivers(
      embedded: embedded,
      onRefresh: controller.refreshMembers,
      onLoadMore: controller.loadMoreMembers,
      hasMore: controller.hasMore,
      hasMorePredicate: () => controller.hasMore,
      scrollKey: const PageStorageKey<String>('memberships-screen-scroll'),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MembershipDirectoryHeader(
                title: controller.pageTitle,
                subtitle: controller.pageSubtitle,
                icon: controller.pageIcon,
                embedded: embedded,
                canAddMember: controller.canAddMember,
                onAddMember: actions.openAddMemberSheet,
              ),
              Obx(
                () => MembershipSummaryStrip(
                  totalCount: controller.totalMembersCount,
                  activeCount: controller.activeMembersCount,
                  suspendedCount: controller.suspendedMembersCount,
                  invitedCount: controller.invitedMembersCount,
                  hasServerSummary: controller.hasServerSummary,
                  isLoading:
                      controller.isLoading.value && controller.members.isEmpty,
                ),
              ),
              MembershipSearchFilterBar(controller: controller),
              SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
        Obx(() {
          final message = controller.refreshErrorMessage.value;
          if (message == null) return const SliverToBoxAdapter(child: SizedBox.shrink());
          return SliverToBoxAdapter(
            child: CustomErrorState(
              title: 'تعذر تحديث قائمة الأعضاء',
              subtitle: message,
              onRetry: controller.refreshMembers,
            ),
          );
        }),
        Obx(() {
          final isLoading = controller.isLoading.value;
          final error = controller.errorMessage.value;
          final isEmpty = controller.members.isEmpty;
          final hasFilter =
              controller.statusFilter.value != null ||
              controller.searchQuery.value.trim().isNotEmpty;

          if (isLoading && isEmpty) {
            return const SliverToBoxAdapter(
              child: CustomStateView.loading(
                presentation: CustomStatePresentation.skeletonOnly,
                skeleton: CustomStateSkeleton(
                  layout: CustomStateSkeletonLayout.list,
                  itemCount: 4,
                  cardHeight: 92,
                  maxColumns: 1,
                  hasLeading: true,
                ),
              ),
            );
          }

          if (error != null && isEmpty) {
            return SliverToBoxAdapter(
              child: CustomErrorState(
                title: 'تعذر جلب قائمة الأعضاء',
                subtitle: error,
                onRetry: controller.refreshMembers,
              ),
            );
          }

          if (isEmpty) {
            return SliverToBoxAdapter(
              child: CustomEmptyState(
                icon: hasFilter
                    ? Icons.search_off_rounded
                    : Icons.people_outline_rounded,
                title: hasFilter
                    ? 'لا يوجد أعضاء مطابقون'
                    : 'لا يوجد أعضاء مسجلون حالياً',
                subtitle: hasFilter
                    ? 'جرّب تغيير كلمات البحث أو تصفية الحالات.'
                    : 'يمكنك البدء بإضافة أعضاء وتعيين أدوارهم وصلاحياتهم.',
                actionLabel: hasFilter ? 'مسح عوامل التصفية' : null,
                onAction: hasFilter ? controller.resetFilters : null,
              ),
            );
          }

          return SliverToBoxAdapter(
            child: MembershipRosterSection(
              members: controller.members,
              totalCount: controller.totalMembersCount,
              hasServerSummary: controller.hasServerSummary,
              onMemberTap: actions.openMemberDetails,
              actionsBuilder: (member) => MembershipCardActionBar(
                onMoreActions:
                    !member.isOwner &&
                        (controller.canChangeMemberRole ||
                            controller.canChangeMemberStatus ||
                            controller.canRemoveMember)
                    ? () => actions.showMemberActions(member)
                    : null,
              ),
            ),
          );
        }),
        SliverToBoxAdapter(
          child: Obx(
            () => CustomCursorLoadMore(
              hasMore: controller.hasMore,
              isLoading: controller.isLoadingMore.value,
              error: controller.loadMoreError.value,
              onPressed: controller.loadMoreMembers,
            ),
          ),
        ),
      ],
    );

    if (embedded) return content;

    return CustomAppScaffold(
      appBarTitle: controller.pageTitle,
      applyDefaultContentPadding: true,
      body: content,
    );
  }
}
