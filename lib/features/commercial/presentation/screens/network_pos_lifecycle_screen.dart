import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart';
import 'package:netsales/features/commercial/presentation/flows/network_pos_lifecycle_presentation_coordinator.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/lifecycle_agreements_tab.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/lifecycle_archive_tab.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/lifecycle_catalog_tab.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/lifecycle_events_tab.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/lifecycle_pinned_tab_bar.dart';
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
    final coordinator = NetworkPosLifecyclePresentationCoordinator(controller);
    final tabEntries = <LifecycleTabEntry>[
      if (controller.canViewAgreements)
        LifecycleTabEntry(
          label: 'الاتفاقيات',
          icon: Icons.description_outlined,
          view: LifecycleAgreementsTab(
            controller: controller,
            coordinator: coordinator,
          ),
          countBuilder: () => controller.agreements.length,
        ),
      if (controller.canViewEvents)
        LifecycleTabEntry(
          label: 'السجل',
          icon: Icons.timeline_rounded,
          view: LifecycleEventsTab(controller: controller),
          countBuilder: () => controller.events.length,
        ),
      if (controller.canViewCatalog)
        LifecycleTabEntry(
          label: 'الكتالوج',
          icon: Icons.local_offer_outlined,
          view: LifecycleCatalogTab(
            controller: controller,
            coordinator: coordinator,
          ),
          countBuilder: () =>
              controller.packages.length + controller.packageDiscounts.length,
        ),
      if (controller.canViewArchive)
        LifecycleTabEntry(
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
                      delegate: LifecyclePinnedTabBarDelegate(
                        controller: controller,
                        tabEntries: tabEntries,
                        onTabSelected: (index) {
                          DefaultTabController.of(tabContext).animateTo(index);
                          controller.onTabChanged(index);
                        },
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
