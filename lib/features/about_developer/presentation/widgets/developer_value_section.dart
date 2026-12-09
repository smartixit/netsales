import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/about_developer/domain/entities/developer_profile_entity.dart';
import 'package:netsales/features/about_developer/presentation/controllers/about_developer_controller.dart';
import 'package:netsales/features/about_developer/presentation/mappers/developer_profile_icon_mapper.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/indicators/custom_segmented_bar.dart';

class DeveloperValueSection extends StatelessWidget {
  const DeveloperValueSection({super.key, required this.controller});

  final AboutDeveloperController controller;

  static const _segments = <CustomSegmentItem>[
    CustomSegmentItem(
      label: 'لماذا NetSales؟',
      icon: Icons.verified_outlined,
    ),
    CustomSegmentItem(
      label: 'منظومة الحلول',
      icon: Icons.widgets_outlined,
    ),
    CustomSegmentItem(
      label: 'الدعم والجودة',
      icon: Icons.support_agent_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  Icons.auto_awesome_outlined,
                  size: 18,
                  color: colors.primary,
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: Text(
                  'مزايا المنظومة والخدمات',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.vMd,
          Obx(
            () => CustomSegmentedBar(
              selectedIndex: controller.selectedTabIndex.value,
              onSegmentChanged: controller.selectTab,
              scrollable: true,
              compact: true,
              padding: EdgeInsets.zero,
              items: _segments,
            ),
          ),
          AppSpacing.vMd,
          Obx(
            () => AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Column(
                key: ValueKey<int>(controller.selectedTabIndex.value),
                children: controller.activePillars
                    .map(
                      (pillar) => Padding(
                        padding: EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _ValuePillarTile(pillar: pillar),
                      ),
                    )
                    .toList(growable: false),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ValuePillarTile extends StatelessWidget {
  const _ValuePillarTile({required this.pillar});

  final DeveloperValuePillar pillar;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              DeveloperProfileIconMapper.toIconData(pillar.icon),
              size: 18,
              color: colors.primary,
            ),
          ),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pillar.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                AppSpacing.vXxs,
                Text(
                  pillar.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
