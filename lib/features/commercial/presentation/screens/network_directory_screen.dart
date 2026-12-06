import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_directory_controller.dart';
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

class NetworkDirectoryScreen extends GetView<NetworkDirectoryController> {
  const NetworkDirectoryScreen({super.key, this.embedded = false});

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
                      ? 'أرشيف الشبكات'
                      : 'دليل الشبكات',
                  subtitle: controller.showArchived.value
                      ? 'استعراض واستعادة الشبكات المؤرشفة.'
                      : 'إدارة كيانات الشبكات وبياناتها ودورة حياتها.',
                  icon: Icons.hub_rounded,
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
                      if (controller.canCreate && !controller.showArchived.value)
                        CustomButton.icon(
                          icon: Icons.add_rounded,
                          tooltip: 'إنشاء شبكة',
                          size: AppButtonSize.small,
                          backgroundColor: colors.executiveGoldAccent,
                          foregroundColor: colors.onPrimary,
                          onPressed: () async {
                            final saved = await Get.toNamed<bool>(
                              AppRoutes.networkEntityCreate,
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
                  searchHint: 'ابحث باسم الشبكة أو بياناتها...',
                  onClearSearch: controller.clearSearch,
                  selectedFilter: controller.showArchived.value
                      ? null
                      : controller.statusFilter.value,
                  filterOptions: controller.showArchived.value
                      ? const []
                      : controller.filterOptions,
                  onFilterChanged: controller.setStatusFilter,
                  resultsCount: controller.isLoading.value &&
                          controller.networks.isEmpty
                      ? null
                      : controller.networks.length,
                  recordLabel: 'شبكة',
                  hasActiveFilters: controller.searchQuery.value.isNotEmpty ||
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
          if (controller.isLoading.value && controller.networks.isEmpty) {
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
              controller.networks.isEmpty) {
            return SliverToBoxAdapter(
              child: CustomErrorState(
                title: controller.showArchived.value
                    ? 'تعذر تحميل أرشيف الشبكات'
                    : 'تعذر تحميل الشبكات',
                subtitle: controller.errorMessage.value,
                onRetry: controller.refreshDirectory,
              ),
            );
          }
          if (controller.networks.isEmpty) {
            return SliverToBoxAdapter(
              child: CustomEmptyState.boxed(
                icon: controller.showArchived.value
                    ? Icons.archive_outlined
                    : Icons.hub_outlined,
                title: controller.showArchived.value
                    ? 'أرشيف الشبكات فارغ'
                    : 'لا توجد شبكات',
                subtitle: controller.showArchived.value
                    ? 'لا توجد شبكات مؤرشفة ضمن نطاق صلاحيتك.'
                    : 'لا توجد كيانات تطابق معايير البحث الحالية.',
              ),
            );
          }
          return SliverList.separated(
            itemCount: controller.networks.length,
            separatorBuilder: (_, _) => AppSpacing.vSm,
            itemBuilder: (context, index) {
              final network = controller.networks[index];
              return Obx(
                () => CommercialEntityCard(
                  key: ValueKey<int>(network.networkId),
                  displayName: network.displayName,
                  reference: network.displayReference,
                  logoUrl: network.networkProfileLogoUrl,
                  ownerName: network.displayOwnerName,
                  phone: network.displayPhone,
                  location: network.displayLocation,
                  watermarkIcon: Icons.hub_rounded,
                  status: EnumPresentationRegistry.resolveNetworkStatus(
                    network.typedStatus,
                    serverLabel: network.statusLabel,
                  ),
                  isArchived: controller.showArchived.value,
                  isRestoring: controller.restoringNetworkIds.contains(network.networkId),
                  onTap: controller.showArchived.value
                      ? null
                      : () async {
                          final changed = await Get.toNamed<bool>(
                            AppRoutes.networkEntityDetails.replaceFirst(
                              ':id',
                              network.networkId.toString(),
                            ),
                          );
                          if (changed == true) {
                            await controller.refreshDirectory();
                          }
                        },
                  onRestore: controller.canRestore
                      ? () => controller.restoreNetwork(network)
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
      appBarTitle: 'إدارة الشبكات',
      applyDefaultContentPadding: true,
      embedded: embedded,
      body: content,
    );
  }
}
