import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_agreement_entity.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart';
import 'package:netsales/features/commercial/presentation/flows/network_pos_lifecycle_presentation_coordinator.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/agreement_detail_sheet.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/lifecycle_shared_widgets.dart';
import 'package:netsales/widgets/badges/custom_chip.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_card_info_bar.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class LifecycleAgreementsTab extends StatelessWidget {
  const LifecycleAgreementsTab({
    super.key,
    required this.controller,
    required this.coordinator,
  });

  final NetworkPosLifecycleController controller;
  final NetworkPosLifecyclePresentationCoordinator coordinator;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => LifecycleTabScrollWrapper(
        onRefresh: () => controller.loadAgreements(refresh: true),
        children: [
          if (controller.canManageAgreements &&
              !(controller.isLoadingAgreements.value &&
                  controller.agreements.isEmpty)) ...[
            CustomButton.primary(
              text: 'إنشاء مسودة اتفاقية جديدة',
              prefix: Icons.add_rounded,
              onPressed: () => coordinator.openDraftEditor(),
            ),
            AppSpacing.vMd,
          ],
          LifecycleAsyncCollectionSection(
            isLoading: controller.isLoadingAgreements.value,
            isEmpty: controller.agreements.isEmpty,
            errorMessage: controller.errorMessage.value,
            errorTitle: 'تعذر تحميل الاتفاقيات',
            onRetry: () => controller.loadAgreements(refresh: true),
            emptyTitle: 'لا توجد اتفاقيات تجارية',
            emptySubtitle:
                'ابدأ بإنشاء مسودة اتفاقية جديدة لتنظيم بنود التعامل.',
            emptyIcon: Icons.description_outlined,
            skeletonCount: 3,
            skeletonHeight: 132,
            isLoadingMore: controller.isLoadingMoreAgreements.value,
            hasMore: controller.hasMoreAgreements,
            onLoadMore: controller.loadMoreAgreements,
            loadMoreLabel: 'تحميل المزيد من الاتفاقيات',
            itemWidgets: controller.agreements
                .map(
                  (agreement) => Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.md),
                    child: _AgreementCard(
                      controller: controller,
                      coordinator: coordinator,
                      agreement: agreement,
                    ),
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

class _AgreementCard extends StatelessWidget {
  const _AgreementCard({
    required this.controller,
    required this.coordinator,
    required this.agreement,
  });

  final NetworkPosLifecycleController controller;
  final NetworkPosLifecyclePresentationCoordinator coordinator;
  final NetworkPosAgreementEntity agreement;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final validityCode = agreement.validityState ?? agreement.status;
    final isEffective = validityCode == 'EFFECTIVE';

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: () => AgreementDetailSheet.show(
        controller: controller,
        coordinator: coordinator,
        agreement: agreement,
      ),
      child: CustomSurfaceCard(
        padding: EdgeInsets.all(AppSpacing.md),
        borderColor: isEffective
            ? colors.success.withValues(alpha: 0.45)
            : colors.outlineVariant.withValues(alpha: 0.65),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: (isEffective ? colors.success : colors.primary)
                        .withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(
                    Icons.description_outlined,
                    size: 18,
                    color: isEffective ? colors.success : colors.primary,
                  ),
                ),
                AppSpacing.hSm,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        agreement.title,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (agreement.reference != null &&
                          agreement.reference!.isNotEmpty)
                        Text(
                          'مرجع: ${agreement.reference}',
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                AppSpacing.hXs,
                CustomStatusBadge(
                  label: controller.agreementValidityLabel(validityCode),
                  tone: controller.agreementValidityTone(validityCode),
                  isCompact: true,
                ),
              ],
            ),
            AppSpacing.vSm,
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.42),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(
                agreement.terms,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ),
            AppSpacing.vSm,
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CustomChip(label: 'الإصدار ${agreement.version}'),
                CustomChip(
                  label: 'عرض البنود كاملة',
                  icon: Icons.open_in_new_rounded,
                  onTap: () => AgreementDetailSheet.show(
                    controller: controller,
                    coordinator: coordinator,
                    agreement: agreement,
                  ),
                ),
              ],
            ),
            AppSpacing.vSm,
            CustomCardInfoBar(
              items: [
                CustomCardInfoItem(
                  icon: Icons.play_circle_outline,
                  text: 'تبدأ: ${agreement.startsAt ?? 'فوري'}',
                  color: colors.onSurfaceVariant,
                ),
                CustomCardInfoItem(
                  icon: Icons.event_busy_outlined,
                  text: 'تنتهي: ${agreement.endsAt ?? 'مفتوح'}',
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
            if (controller.canManageAgreements &&
                (agreement.isDraft || agreement.isActive)) ...[
              AppSpacing.vMd,
              LifecycleAgreementActionsRow(
                agreement: agreement,
                canManage: controller.canManageAgreements,
                coordinator: coordinator,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
