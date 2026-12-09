import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/routing/app_navigation.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/commercial/presentation/controllers/pos_directory_controller.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_card.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_page_hero_card.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';
import 'package:netsales/widgets/inputs/custom_search_filter_bar.dart';
import 'package:netsales/widgets/layouts/custom_refreshable_page.dart';
import 'package:netsales/widgets/lists/custom_cursor_load_more.dart';

class PosDirectoryScreen extends GetView<PosDirectoryController> {
  const PosDirectoryScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final content = CustomRefreshablePage.slivers(
      embedded: embedded,
      maxContentWidth: 760,
      onRefresh: controller.refreshDirectory,
      onLoadMore: controller.loadMore,
      hasMorePredicate: () => controller.hasMore,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Obx(
                () => CustomPageHeroCard(
                  title: controller.showArchived.value
                      ? 'أرشيف نقاط البيع'
                      : 'دليل نقاط البيع',
                  subtitle: controller.showArchived.value
                      ? 'استعراض واستعادة نقاط البيع المؤرشفة.'
                      : 'إدارة كيانات نقاط البيع وبياناتها ودورة حياتها.',
                  icon: Icons.storefront_rounded,
                  action: Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      CustomButton.icon(
                        icon: controller.showArchived.value
                            ? Icons.arrow_forward_rounded
                            : Icons.archive_outlined,
                        tooltip: controller.showArchived.value
                            ? 'العودة للنشطة'
                            : 'عرض الأرشيف',
                        size: AppButtonSize.small,
                        backgroundColor: colors.surface.withValues(alpha: 0.9),
                        foregroundColor: colors.primary,
                        onPressed: controller.toggleArchiveView,
                      ),
                      if (controller.canCreate &&
                          !controller.showArchived.value)
                        CustomButton.icon(
                          icon: Icons.add_rounded,
                          tooltip: 'إنشاء نقطة بيع',
                          size: AppButtonSize.small,
                          backgroundColor: colors.executiveGoldAccent,
                          foregroundColor: colors.onPrimary,
                          onPressed: () async {
                            final saved =
                                await AppNavigation.toNamedResult<bool>(
                                  AppRoutes.posEntityCreate,
                                );
                            if (saved == true) {
                              await controller.refreshDirectory();
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ),
              AppSpacing.vXs,
              Obx(
                () => CustomSearchFilterBar<String?>(
                  searchController: controller.searchController,
                  searchQuery: controller.searchQuery.value,
                  searchHint: 'ابحث باسم نقطة البيع أو بياناتها...',
                  onClearSearch: controller.clearSearch,
                  selectedFilter: controller.showArchived.value
                      ? null
                      : controller.statusFilter.value,
                  filterOptions: controller.showArchived.value
                      ? const []
                      : const [
                          CustomSearchFilterOption(value: null, label: 'الكل'),
                          CustomSearchFilterOption(
                            value: 'ACTIVE',
                            label: 'نشطة',
                          ),
                          CustomSearchFilterOption(
                            value: 'PENDING',
                            label: 'قيد المراجعة',
                          ),
                          CustomSearchFilterOption(
                            value: 'INACTIVE',
                            label: 'مجمّدة',
                          ),
                          CustomSearchFilterOption(
                            value: 'REJECTED',
                            label: 'مرفوضة',
                          ),
                          CustomSearchFilterOption(
                            value: 'BANNED',
                            label: 'محظورة',
                          ),
                        ],
                  onFilterChanged: controller.setStatusFilter,
                  resultsCount:
                      controller.isLoading.value && controller.points.isEmpty
                      ? null
                      : controller.points.length,
                  recordLabel: 'نقطة بيع',
                  hasActiveFilters:
                      controller.searchQuery.value.isNotEmpty ||
                      controller.statusFilter.value != null,
                  onClearAll: () {
                    controller.clearSearch();
                    controller.setStatusFilter(null);
                  },
                ),
              ),
              AppSpacing.vSm,
            ],
          ),
        ),
        Obx(() {
          if (controller.isLoading.value && controller.points.isEmpty) {
            return const SliverToBoxAdapter(
              child: CustomStateView.loading(
                presentation: CustomStatePresentation.skeletonOnly,
                skeleton: CustomStateSkeleton(
                  layout: CustomStateSkeletonLayout.list,
                  itemCount: 5,
                  cardHeight: 136,
                  hasLeading: true,
                ),
              ),
            );
          }
          if (controller.errorMessage.value != null &&
              controller.points.isEmpty) {
            return SliverToBoxAdapter(
              child: CustomErrorState(
                title: controller.showArchived.value
                    ? 'تعذر تحميل أرشيف نقاط البيع'
                    : 'تعذر تحميل نقاط البيع',
                subtitle: controller.errorMessage.value,
                onRetry: controller.refreshDirectory,
              ),
            );
          }
          if (controller.points.isEmpty) {
            return SliverToBoxAdapter(
              child: CustomEmptyState.boxed(
                icon: controller.showArchived.value
                    ? Icons.archive_outlined
                    : Icons.storefront_outlined,
                title: controller.showArchived.value
                    ? 'أرشيف نقاط البيع فارغ'
                    : 'لا توجد نقاط بيع',
                subtitle: controller.showArchived.value
                    ? 'لا توجد نقاط بيع مؤرشفة ضمن نطاق صلاحيتك.'
                    : 'لا توجد كيانات تطابق معايير البحث الحالية.',
              ),
            );
          }
          return SliverList.separated(
            itemCount: controller.points.length,
            separatorBuilder: (_, _) => AppSpacing.vSm,
            itemBuilder: (context, index) {
              final pos = controller.points[index];
              return Obx(
                () => CommercialEntityCard(
                  key: ValueKey<int>(pos.posId),
                  displayName: pos.displayName,
                  reference: pos.displayReference,
                  logoUrl: pos.posProfileLogoUrl,
                  ownerName: pos.displayOwnerName,
                  phone: pos.displayPhone,
                  location: pos.displayAdministrativeArea,
                  watermarkIcon: Icons.storefront_rounded,
                  status: EnumPresentationRegistry.resolvePosStatus(
                    pos.typedStatus,
                    serverLabel: pos.statusLabel,
                  ),
                  isArchived: controller.showArchived.value,
                  isRestoring: controller.restoringPosIds.contains(pos.posId),
                  onTap: controller.showArchived.value
                      ? null
                      : () async {
                          await AppNavigation.toNamedResult<bool>(
                            AppRoutes.posEntityDetails.replaceFirst(
                              ':id',
                              pos.posId.toString(),
                            ),
                          );
                          await controller.refreshDirectory();
                        },
                  onRestore: controller.canRestore
                      ? () => controller.restorePos(pos)
                      : null,
                ),
              );
            },
          );
        }),
        SliverToBoxAdapter(
          child: Obx(
            () => CustomCursorLoadMore(
              hasMore: controller.hasMore,
              isLoading: controller.isLoadingMore.value,
              error: controller.loadMoreError.value,
              onPressed: controller.loadMore,
            ),
          ),
        ),
      ],
    );
    if (embedded) return content;
    return CustomAppScaffold(
      appBarTitle: 'إدارة نقاط البيع',
      applyDefaultContentPadding: true,
      embedded: embedded,
      body: content,
    );
  }
}
