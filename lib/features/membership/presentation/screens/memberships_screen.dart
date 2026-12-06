import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/features/membership/presentation/controllers/base_memberships_controller.dart';
import 'package:netsales/features/membership/presentation/controllers/network_memberships_controller.dart';
import 'package:netsales/features/membership/presentation/controllers/pos_memberships_controller.dart';
import 'package:netsales/features/membership/presentation/flows/membership_presentation_coordinator.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_card.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_search_filter_bar.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_card_action_bar.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/layouts/custom_refreshable_page.dart';
import 'package:netsales/widgets/lists/custom_cursor_load_more.dart';

/// واجهة استعراض وإدارة أعضاء مساحة العمل الموحدة (MembershipsScreen)
///
/// تجسد المعمارية المؤسسية النظيفة (Enterprise Clean Architecture):
/// - كلاس واحد في ملف واحد بمسؤولية واحدة واضحة (One Public Class Per File).
/// - واجهة تصريحية بحتة (Pure Declarative UI) خالية تماماً من منطق الأعمال والشروط المتفرعة.
/// - تعتمد نمط الاستراتيجية (Strategy Pattern) باستهلاك العقد المعماري الموحد [BaseMembershipsController].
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
        // 1. ترويسة الصفحة وبطاقات المؤشرات والبحث والتصفية
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        controller.pageIcon,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        size: 22,
                      ),
                    ),
                  ),
                  AppSpacing.hSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.pageTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: AppSpacing.xxs),
                        Text(
                          controller.pageSubtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (controller.canAddMember) ...[
                    AppSpacing.hSm,
                    CustomButton.primary(
                      text: 'إضافة',
                      icon: Icons.person_add_alt_1_rounded,
                      size: AppButtonSize.small,
                      onPressed: actions.openAddMemberSheet,
                    ),
                  ],
                ],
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

        // 2. حالات القائمة (تحميل، خطأ، فراغ) أو عناصر بطاقات الأعضاء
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
                  cardHeight: 156,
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

          final memberCount = controller.members.length;
          return SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              if (index.isOdd) return AppSpacing.vSm;
              final memberIndex = index ~/ 2;
              final member = controller.members[memberIndex];

              return MembershipCard(
                key: ValueKey<String>('workspace-member-${member.id}'),
                member: member,
                onDetails: () => actions.openMemberDetails(member),
                actions: MembershipCardActionBar(
                  isNetworkView: controller.isNetworkView,
                  isActive: member.isActive,
                  isOwner: member.isOwner,
                  onDetails: () => actions.openMemberDetails(member),
                  onMoreActions: () => actions.showMemberActions(member),
                  onChangeRole:
                      controller.canChangeMemberRole && !member.isOwner
                      ? () => actions.openChangeRoleSheet(member)
                      : null,
                  onToggleStatus:
                      controller.canChangeMemberStatus && !member.isOwner
                      ? () => actions.promptToggleMemberStatus(member)
                      : null,
                  onRemove: controller.canRemoveMember && !member.isOwner
                      ? () => actions.promptRemoveMember(member)
                      : null,
                ),
              );
            }, childCount: memberCount == 0 ? 0 : memberCount * 2 - 1),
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

    return Obx(
      () => CustomAppScaffold(
        appBarTitle: controller.pageTitle,
        applyDefaultContentPadding: true,
        body: content,
      ),
    );
  }
}
