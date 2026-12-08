import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/shapes/custom_circle_shape.dart';

class RelationshipExecutiveHero extends StatelessWidget {
  const RelationshipExecutiveHero({super.key, required this.controller});

  final NetworkPosLifecycleController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final relationship = controller.relationship;
    final isActive = relationship?.isActive ?? true;
    final networkName =
        relationship?.displayNetworkName ?? 'الشبكة #${controller.networkId}';
    final posName =
        relationship?.displayPosName ?? 'نقطة البيع #${controller.posId}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: colors.executiveHeroGradient,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.14),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xl),
                child: Stack(
                  children: [
                    CustomCircleShape(left: -34.r, top: -38.r, size: 120.r),
                    CustomCircleShape(right: -28.r, bottom: -24.r, size: 96.r),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md,
                        44.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _DualPartyHeader(
                                  networkName: networkName,
                                  posName: posName,
                                  isNetworkScope: controller.isNetworkScope,
                                ),
                              ),
                              AppSpacing.hSm,
                              CustomStatusBadge(
                                label: isActive ? 'مفعّلة' : 'غير مفعّلة',
                                tone: isActive
                                    ? SemanticTone.success
                                    : SemanticTone.neutral,
                                isCompact: true,
                              ),
                            ],
                          ),
                          AppSpacing.vSm,
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _CopyableIdChip(
                                networkPosId: controller.networkPosId,
                                onTap: controller.copyRelationshipId,
                              ),
                              if (relationship != null)
                                _MetaInfoPill(
                                  icon: Icons.calendar_today_outlined,
                                  label:
                                      'الربط: ${relationship.formattedLinkedDate}',
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: -26.h,
              child: Obx(
                () => _OverlappingKpiStrip(
                  agreementsCount: controller.agreements.length,
                  discountsCount: controller.packageDiscounts.length,
                  packagesCount: controller.packages.length,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 36.h),
        if (controller.canViewRelationshipWallet)
          CustomButton.secondary(
            text: 'دفتر أستاذ العلاقة والالتزامات المالية',
            prefix: Icons.account_balance_wallet_outlined,
            onPressed: controller.openRelationshipWallet,
          ),
      ],
    );
  }
}

class _DualPartyHeader extends StatelessWidget {
  const _DualPartyHeader({
    required this.networkName,
    required this.posName,
    required this.isNetworkScope,
  });

  final String networkName;
  final String posName;
  final bool isNetworkScope;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final primaryParty = isNetworkScope ? posName : networkName;
    final secondaryParty = isNetworkScope ? networkName : posName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isNetworkScope ? 'نقطة البيع المرتبطة' : 'الشبكة المزوّدة',
          style: textTheme.labelSmall?.copyWith(
            color: colors.executiveGoldAccent,
            fontWeight: FontWeight.w800,
          ),
        ),
        AppSpacing.vXxs,
        Text(
          primaryParty,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        AppSpacing.vXxs,
        Row(
          children: [
            Icon(
              Icons.swap_horiz_rounded,
              size: 16,
              color: colors.executiveGoldAccent,
            ),
            AppSpacing.hXxs,
            Expanded(
              child: Text(
                secondaryParty,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.86),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CopyableIdChip extends StatelessWidget {
  const _CopyableIdChip({required this.networkPosId, required this.onTap});

  final int networkPosId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.full),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.24),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.tag_rounded, size: 13, color: Colors.white),
            AppSpacing.hXxs,
            Text(
              'العلاقة #$networkPosId',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            AppSpacing.hXxs,
            const Icon(Icons.copy_rounded, size: 12, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _MetaInfoPill extends StatelessWidget {
  const _MetaInfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white.withValues(alpha: 0.9)),
          AppSpacing.hXxs,
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.92),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _OverlappingKpiStrip extends StatelessWidget {
  const _OverlappingKpiStrip({
    required this.agreementsCount,
    required this.discountsCount,
    required this.packagesCount,
  });

  final int agreementsCount;
  final int discountsCount;
  final int packagesCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _HeroKpiTile(label: 'الاتفاقيات', value: '$agreementsCount'),
          ),
          _StripDivider(color: colors.outlineVariant),
          Expanded(
            child: _HeroKpiTile(label: 'الخصومات', value: '$discountsCount'),
          ),
          _StripDivider(color: colors.outlineVariant),
          Expanded(
            child: _HeroKpiTile(label: 'الباقات', value: '$packagesCount'),
          ),
        ],
      ),
    );
  }
}

class _HeroKpiTile extends StatelessWidget {
  const _HeroKpiTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w900,
            color: colors.primary,
          ),
        ),
        AppSpacing.vXxs,
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _StripDivider extends StatelessWidget {
  const _StripDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 26,
      color: color.withValues(alpha: 0.65),
    );
  }
}
