import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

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

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            colors.primary.withValues(alpha: 0.12),
            colors.surface,
            colors.secondary.withValues(alpha: 0.06),
          ],
        ),
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Stack(
          children: [
            Positioned(
              left: -18,
              top: -18,
              child: Icon(
                Icons.handshake_outlined,
                size: 132,
                color: colors.primary.withValues(alpha: 0.05),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(AppSpacing.md),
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
                      _CopyableIdChip(networkPosId: controller.networkPosId),
                      if (relationship != null)
                        _MetaInfoPill(
                          icon: Icons.calendar_today_outlined,
                          label: 'الربط: ${relationship.formattedLinkedDate}',
                        ),
                    ],
                  ),
                  AppSpacing.vMd,
                  Obx(
                    () => _ExecutiveKpiStrip(
                      agreementsCount: controller.agreements.length,
                      discountsCount: controller.packageDiscounts.length,
                      packagesCount: controller.packages.length,
                    ),
                  ),
                  if (controller.canViewRelationshipWallet) ...[
                    AppSpacing.vMd,
                    SizedBox(
                      width: double.infinity,
                      child: CustomButton.secondary(
                        text: 'فتح محفظة العلاقة التجارية',
                        prefix: Icons.account_balance_wallet_outlined,
                        onPressed: () => Get.toNamed<void>(
                      AppRoutes.posWalletStatement,
                      arguments: {
                        'network_id': controller.networkId,
                        'pos_id': controller.posId,
                      },
                    ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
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
            color: colors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        AppSpacing.vXxs,
        Text(
          primaryParty,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: colors.onSurface,
          ),
        ),
        AppSpacing.vXxs,
        Row(
          children: [
            Icon(
              Icons.swap_horiz_rounded,
              size: 16,
              color: colors.primary,
            ),
            AppSpacing.hXxs,
            Expanded(
              child: Text(
                secondaryParty,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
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
  const _CopyableIdChip({required this.networkPosId});

  final int networkPosId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.full),
      onTap: () {
        Clipboard.setData(ClipboardData(text: '$networkPosId'));
        CustomSnackbar.show(
          title: 'تم النسخ',
          message: 'تم نسخ رقم العلاقة #$networkPosId',
          type: SnackType.info,
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: colors.primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: colors.primary.withValues(alpha: 0.22),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.tag_rounded, size: 13, color: colors.primary),
            AppSpacing.hXxs,
            Text(
              'العلاقة #$networkPosId',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            AppSpacing.hXxs,
            Icon(Icons.copy_rounded, size: 12, color: colors.primary),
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
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: colors.onSurfaceVariant),
          AppSpacing.hXxs,
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExecutiveKpiStrip extends StatelessWidget {
  const _ExecutiveKpiStrip({
    required this.agreementsCount,
    required this.discountsCount,
    required this.packagesCount,
  });

  final int agreementsCount;
  final int discountsCount;
  final int packagesCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _HeroKpiTile(
            label: 'الاتفاقيات',
            value: '$agreementsCount',
            icon: Icons.description_outlined,
          ),
        ),
        AppSpacing.hXs,
        Expanded(
          child: _HeroKpiTile(
            label: 'الخصومات',
            value: '$discountsCount',
            icon: Icons.local_offer_outlined,
          ),
        ),
        AppSpacing.hXs,
        Expanded(
          child: _HeroKpiTile(
            label: 'الباقات',
            value: '$packagesCount',
            icon: Icons.inventory_2_outlined,
          ),
        ),
      ],
    );
  }
}

class _HeroKpiTile extends StatelessWidget {
  const _HeroKpiTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(AppSpacing.xxs),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 15, color: colors.primary),
          ),
          AppSpacing.hXs,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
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
