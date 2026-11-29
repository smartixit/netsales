import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/features/commercial/presentation/controllers/pos_directory_controller.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_card.dart';
import 'package:netsales/widgets/cards/custom_page_hero_card.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';
import 'package:netsales/widgets/inputs/custom_search_filter_bar.dart';
import 'package:netsales/widgets/layouts/custom_refreshable_page.dart';
import 'package:netsales/widgets/lists/custom_cursor_load_more.dart';

class PosDirectoryScreen extends GetView<PosDirectoryController> {
  const PosDirectoryScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final content = CustomRefreshablePage.slivers(
      embedded: embedded,
      onRefresh: controller.refreshDirectory,
      onLoadMore: controller.loadMore,
      hasMorePredicate: () => controller.hasMore,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CustomPageHeroCard(
                title: 'نقاط البيع',
                subtitle: 'إدارة الكيانات وبياناتها الأساسية ومتابعة دورة حياتها.',
                icon: Icons.storefront_rounded,
              ),
              Obx(() => controller.canCreate && !controller.showArchived.value
                  ? CustomButton.primary(
                      text: 'إنشاء نقطة بيع',
                      prefix: Icons.add_rounded,
                      onPressed: () async {
                        final saved = await Get.toNamed<bool>(AppRoutes.posEntityCreate);
                        if (saved == true) await controller.refreshDirectory();
                      },
                    )
                  : const SizedBox.shrink()),
              Obx(() => CustomButton.secondary(
                text: controller.showArchived.value ? 'العودة إلى نقاط البيع النشطة' : 'عرض أرشيف نقاط البيع',
                prefix: controller.showArchived.value ? Icons.arrow_forward_rounded : Icons.archive_outlined,
                onPressed: controller.toggleArchiveView,
              )),
              AppSpacing.vSm,
              Obx(() => CustomSearchFilterBar<String?>(
                searchController: controller.searchController,
                searchQuery: controller.searchQuery.value,
                searchHint: 'ابحث باسم نقطة البيع أو بياناتها...',
                onClearSearch: controller.clearSearch,
                selectedFilter: controller.showArchived.value ? null : controller.statusFilter.value,
                filterOptions: controller.showArchived.value ? const [] : const [
                  CustomSearchFilterOption(value: null, label: 'الكل'),
                  CustomSearchFilterOption(value: 'ACTIVE', label: 'نشطة'),
                  CustomSearchFilterOption(value: 'PENDING', label: 'قيد المراجعة'),
                  CustomSearchFilterOption(value: 'INACTIVE', label: 'مجمّدة'),
                  CustomSearchFilterOption(value: 'REJECTED', label: 'مرفوضة'),
                  CustomSearchFilterOption(value: 'BANNED', label: 'محظورة'),
                ],
                onFilterChanged: controller.setStatusFilter,
              )),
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
                  cardHeight: 152,
                  hasLeading: true,
                ),
              ),
            );
          }
          if (controller.errorMessage.value != null && controller.points.isEmpty) {
            return SliverToBoxAdapter(
              child: CustomErrorState(
                title: controller.showArchived.value ? 'تعذر تحميل أرشيف نقاط البيع' : 'تعذر تحميل نقاط البيع',
                subtitle: controller.errorMessage.value,
                onRetry: controller.refreshDirectory,
              ),
            );
          }
          if (controller.points.isEmpty) {
            return SliverToBoxAdapter(
              child: CustomEmptyState(
                icon: controller.showArchived.value ? Icons.archive_outlined : Icons.storefront_outlined,
                title: controller.showArchived.value ? 'أرشيف نقاط البيع فارغ' : 'لا توجد نقاط بيع',
                subtitle: controller.showArchived.value
                    ? 'لا توجد نقاط بيع مؤرشفة ضمن نطاق صلاحيتك.'
                    : 'لا توجد كيانات تطابق معايير البحث الحالية.',
              ),
            );
          }
          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final pos = controller.points[index];
                return Obx(
                  () => CommercialEntityCard(
                    key: ValueKey<int>(pos.posId),
                    displayName: pos.displayName,
                    reference: pos.displayReference,
                    logoUrl: pos.posProfileLogoUrl,
                    ownerName: pos.displayOwnerName,
                    phone: pos.displayPhone,
                    location: pos.displayLocation,
                    status: EnumPresentationRegistry.resolvePosStatus(
                      pos.typedStatus,
                      serverLabel: pos.statusLabel,
                    ),
                    isArchived: controller.showArchived.value,
                    isRestoring: controller.isRestoring.value,
                    onTap: controller.showArchived.value
                        ? null
                        : () async {
                            final changed = await Get.toNamed<bool>(
                              AppRoutes.posEntityDetails.replaceFirst(
                                ':id',
                                pos.posId.toString(),
                              ),
                            );
                            if (changed == true) await controller.refreshDirectory();
                          },
                    onRestore: controller.canRestore
                        ? () => controller.restorePos(pos)
                        : null,
                  ),
                );
              },
              childCount: controller.points.length,
            ),
          );
        }),
        SliverToBoxAdapter(
          child: Obx(() => CustomCursorLoadMore(
            hasMore: controller.hasMore,
            isLoading: controller.isLoadingMore.value,
            error: controller.loadMoreError.value,
            onPressed: controller.loadMore,
          )),
        ),
      ],
    );
    if (embedded) return content;
    return CustomAppScaffold(
      appBarTitle: 'إدارة نقاط البيع',
      body: content,
    );
  }
}
