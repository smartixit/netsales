import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart';
import 'package:netsales/widgets/badges/custom_chip.dart';
import 'package:netsales/widgets/indicators/custom_segmented_bar.dart';

class LifecycleTabEntry {
  const LifecycleTabEntry({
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

class LifecyclePinnedTabBarDelegate extends SliverPersistentHeaderDelegate {
  const LifecyclePinnedTabBarDelegate({
    required this.controller,
    required this.tabEntries,
    required this.onTabSelected,
  });

  final NetworkPosLifecycleController controller;
  final List<LifecycleTabEntry> tabEntries;
  final ValueChanged<int> onTabSelected;

  @override
  double get minExtent => 66;

  @override
  double get maxExtent => 66;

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
          child: Obx(() {
            if (tabEntries.length < 2) {
              final single = tabEntries.first;
              return Align(
                alignment: AlignmentDirectional.centerStart,
                child: CustomChip(
                  label: '${single.label} (${single.countBuilder()})',
                  icon: single.icon,
                ),
              );
            }

            final selectedIndex = controller.activeTabIndex.value.clamp(
              0,
              tabEntries.length - 1,
            );

            return CustomSegmentedBar(
              selectedIndex: selectedIndex,
              onSegmentChanged: onTabSelected,
              scrollable: true,
              compact: true,
              minSegmentWidth: 104,
              maxSegmentWidth: 168,
              items: tabEntries
                  .map(
                    (entry) => CustomSegmentItem(
                      label: entry.label,
                      icon: entry.icon,
                      count: entry.countBuilder(),
                    ),
                  )
                  .toList(growable: false),
            );
          }),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant LifecyclePinnedTabBarDelegate oldDelegate) =>
      oldDelegate.tabEntries.length != tabEntries.length;
}
