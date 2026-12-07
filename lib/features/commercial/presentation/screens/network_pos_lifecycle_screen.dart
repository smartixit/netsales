import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/lifecycle_agreements_tab.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/lifecycle_archive_tab.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/lifecycle_catalog_tab.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/lifecycle_events_tab.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/relationship_executive_hero.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';

class NetworkPosLifecycleScreen extends GetView<NetworkPosLifecycleController> {
  const NetworkPosLifecycleScreen({super.key, required this.controllerTag});

  final String controllerTag;

  @override
  String? get tag => controllerTag;

  @override
  Widget build(BuildContext context) {
    final tabEntries = <_LifecycleTabEntry>[
      if (controller.canViewAgreements)
        _LifecycleTabEntry(
          label: 'الاتفاقيات',
          icon: Icons.description_outlined,
          view: LifecycleAgreementsTab(controller: controller),
          countBuilder: () => controller.agreements.length,
        ),
      if (controller.canViewEvents)
        _LifecycleTabEntry(
          label: 'السجل',
          icon: Icons.timeline_rounded,
          view: LifecycleEventsTab(controller: controller),
          countBuilder: () => controller.events.length,
        ),
      if (controller.canViewCatalog)
        _LifecycleTabEntry(
          label: 'الكتالوج',
          icon: Icons.local_offer_outlined,
          view: LifecycleCatalogTab(controller: controller),
          countBuilder: () =>
              controller.packages.length + controller.packageDiscounts.length,
        ),
      if (controller.canViewArchive)
        _LifecycleTabEntry(
          label: 'الأرشيف',
          icon: Icons.archive_outlined,
          view: LifecycleArchiveTab(controller: controller),
          countBuilder: () =>
              controller.archivedLinks.length +
              controller.trashedPackageDiscounts.length,
        ),
    ];

    return CustomAppScaffold(
      appBarTitle: 'دورة حياة العلاقة التجارية',
      body: tabEntries.isEmpty
          ? const Center(
              child: CustomEmptyState.compact(
                title: 'لا توجد صلاحيات لعرض أقسام هذه العلاقة',
                subtitle: 'تواصل مع مدير المنشأة لتفعيل صلاحيات المتابعة.',
                icon: Icons.lock_outline_rounded,
              ),
            )
          : DefaultTabController(
              length: tabEntries.length,
              child: Builder(
                builder: (tabContext) => NestedScrollView(
                  headerSliverBuilder: (context, _) => [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.md,
                          AppSpacing.md,
                          AppSpacing.sm,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 760),
                            child: RelationshipExecutiveHero(
                              controller: controller,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _PinnedPillTabBarDelegate(
                        tabEntries: tabEntries,
                        onTap: controller.onTabChanged,
                      ),
                    ),
                  ],
                  body: NotificationListener<ScrollEndNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.axis == Axis.horizontal) {
                        final tabIndex = DefaultTabController.of(tabContext)
                            .index;
                        controller.onTabChanged(tabIndex);
                      }
                      return false;
                    },
                    child: TabBarView(
                      children: tabEntries
                          .map((entry) => entry.view)
                          .toList(growable: false),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _LifecycleTabEntry {
  const _LifecycleTabEntry({
    required this.label,
    required this.icon,
    required this.view,
    required this.countBuilder,
  });

  final String label;
  final IconData icon;
  final Widget view;
  final int Function() countBuilder;
}

class _PinnedPillTabBarDelegate extends SliverPersistentHeaderDelegate {
  const _PinnedPillTabBarDelegate({
    required this.tabEntries,
    required this.onTap,
  });

  final List<_LifecycleTabEntry> tabEntries;
  final ValueChanged<int> onTap;

  @override
  double get minExtent => 60;

  @override
  double get maxExtent => 60;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        boxShadow: overlapsContent
            ? [
                BoxShadow(
                  color: colors.shadow.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: TabBar(
              isScrollable: tabEntries.length > 3,
              tabAlignment: tabEntries.length > 3
                  ? TabAlignment.start
                  : TabAlignment.fill,
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: colors.primary.withValues(alpha: 0.25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              labelColor: colors.primary,
              unselectedLabelColor: colors.onSurfaceVariant,
              labelStyle: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
              unselectedLabelStyle: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
              onTap: onTap,
              tabs: tabEntries
                  .map(
                    (entry) => Tab(
                      height: 40,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(entry.icon, size: 16),
                          AppSpacing.hXxs,
                          Text(entry.label),
                          Obx(() {
                            final count = entry.countBuilder();
                            if (count <= 0) return const SizedBox.shrink();
                            return Padding(
                              padding: EdgeInsets.only(right: AppSpacing.xxs),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.full,
                                  ),
                                ),
                                child: Text(
                                  '$count',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 10,
                                      ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedPillTabBarDelegate oldDelegate) =>
      oldDelegate.tabEntries.length != tabEntries.length;
}
