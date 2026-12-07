import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/commercial/presentation/controllers/base_commercial_directory_controller.dart';
import 'package:netsales/features/commercial/presentation/flows/commercial_presentation_coordinator.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_partner_card.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_directory_search_filter_header.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_partner_card_actions.dart';
import 'package:netsales/widgets/cards/custom_page_hero_card.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/layouts/custom_refreshable_page.dart';
import 'package:netsales/widgets/lists/custom_cursor_load_more.dart';

/// واجهة استعراض وإدارة دليل الشركاء والعلاقات التجارية الموحدة (CommercialDirectoryScreen)
///
/// تجسد المعمارية المؤسسية النظيفة (Enterprise Clean Architecture):
/// - كلاس واحد في ملف واحد بمسؤولية واحدة واضحة (One Public Class Per File).
/// - واجهة تصريحية بحتة (Pure Declarative UI) خالية تماماً من منطق الأعمال والشروط المتفرعة.
/// - تعتمد نمط الاستراتيجية (Strategy Pattern) باستهلاك العقد المعماري الموحد [BaseCommercialDirectoryController]،
///   بحيث تتكيف الشاشة تلقائياً وفق مساحة العمل المحقونة (مساحة الشبكة أو نقطة البيع).
class CommercialDirectoryScreen
    extends GetView<BaseCommercialDirectoryController> {
  const CommercialDirectoryScreen({
    super.key,
    this.embedded = false,
    this.isNetwork,
    this.controllerTag,
  });

  final String? controllerTag;

  @override
  String? get tag => controllerTag;

  final bool embedded;
  final bool? isNetwork;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final presentation = CommercialPresentationCoordinator(controller);
    final content = CustomRefreshablePage.slivers(
      embedded: embedded,
      onRefresh: controller.refreshDirectory,
      onLoadMore: controller.loadMoreLinks,
      hasMore: controller.hasMore,
      hasMorePredicate: () => controller.hasMore,
      scrollKey: const PageStorageKey<String>('commercial-directory-scroll'),
      slivers: [
        // 1. ترويسة الصفحة وبطاقات المؤشرات والبحث والتصفية
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Obx(
                () => CustomPageHeroCard(
                  title: controller.pageTitle,
                  subtitle: controller.pageSubtitle,
                  icon: controller.pageIcon,
                  action: controller.hasHeaderAction
                      ? CustomButton.icon(
                          tooltip: controller.isNetworkView
                              ? 'دعوة نقطة بيع'
                              : 'ربط مزود شبكة',
                          icon: controller.isNetworkView
                              ? Icons.qr_code_rounded
                              : Icons.qr_code_scanner_rounded,
                          backgroundColor: colors.surfaceContainer,
                          foregroundColor: colors.primary,
                          shape: AppButtonShape.rounded,
                          size: AppButtonSize.small,
                          onPressed: controller.onHeaderAction,
                        )
                      : null,
                ),
              ),

              CommercialDirectorySearchFilterHeader(controller: controller),
            ],
          ),
        ),

        // 2. حالات القائمة (تحميل، خطأ، فراغ) أو بطاقات الشركاء التجاريين
        Obx(() {
          final isLoading = controller.isLoading.value;
          final error = controller.errorMessage.value;
          final isEmpty = controller.links.isEmpty;
          final hasFilter =
              controller.statusFilter.value != null ||
              controller.selectedScopeId.value != null ||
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
                title: 'تعذر جلب الشركاء التجاريين',
                subtitle: error,
                onRetry: controller.refreshDirectory,
              ),
            );
          }

          if (isEmpty) {
            return SliverToBoxAdapter(
              child: CustomEmptyState(
                icon: hasFilter
                    ? Icons.search_off_rounded
                    : (controller.isNetworkView
                          ? Icons.storefront_outlined
                          : Icons.hub_outlined),
                title: hasFilter
                    ? 'لا يوجد شركاء مطابقين للبحث'
                    : (controller.isNetworkView
                          ? 'لا توجد نقاط بيع مرتبطة حالياً'
                          : 'لا توجد شبكات تزويد مرتبطة حالياً'),
                subtitle: hasFilter
                    ? 'جرّب تغيير كلمات البحث أو تصفية الحالات.'
                    : (controller.isNetworkView
                          ? 'قم بمشاركة رمز دعوة الانضمام (QR) لربط أول نقطة بيع بشبكتك.'
                          : 'قم بمسح رمز QR لدعوة المزود لإتمام الارتباط التجاري.'),
                actionLabel: hasFilter ? 'مسح عوامل التصفية' : null,
                onAction: hasFilter ? controller.resetFilters : null,
              ),
            );
          }

          final linkCount = controller.links.length;
          return SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              if (index.isOdd) return AppSpacing.vSm;
              final linkIndex = index ~/ 2;
              final link = controller.links[linkIndex];

              return CommercialPartnerCard(
                key: ValueKey<int>(link.networkPosId),
                link: link,
                isNetworkView: controller.isNetworkView,
                onTap: () {
                  Get.back<void>();
                  Get.toNamed<void>(
                    AppRoutes.posWalletStatement,
                    arguments: {
                      'network_id': link.networkId,
                      'pos_id': link.posId,
                    },
                  );
                },
                actions: CommercialPartnerCardActions(
                  isNetworkView: controller.isNetworkView,
                  onViewDetails: () => presentation.openPartnerDetails(link),
                  onMoreActions: () => presentation.showPartnerActions(link),
                ),
              );
            }, childCount: linkCount == 0 ? 0 : (linkCount * 2) - 1),
          );
        }),

        // 3. ذيل التحميل الإضافي الموحد (CustomCursorLoadMore)
        SliverToBoxAdapter(
          child: Obx(
            () => CustomCursorLoadMore(
              hasMore: controller.hasMore,
              isLoading: controller.isLoadingMore.value,
              error: controller.loadMoreError.value,
              onPressed: controller.loadMoreLinks,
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
        embedded: embedded,
        body: content,
      ),
    );
  }
}
