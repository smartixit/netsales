import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/catalog/domain/entities/package_pos_discount_entity.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/lifecycle_shared_widgets.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_card_info_bar.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class LifecycleArchiveTab extends StatelessWidget {
  const LifecycleArchiveTab({super.key, required this.controller});

  final NetworkPosLifecycleController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => LifecycleTabScrollWrapper(
        onRefresh: controller.refreshArchive,
        children: [
          LifecycleSectionHeading(
            title: 'العلاقات المؤرشفة',
            icon: Icons.archive_outlined,
            count: controller.archivedLinks.length,
          ),
          AppSpacing.vSm,
          LifecycleAsyncCollectionSection(
            isLoading: controller.isLoadingArchive.value,
            isEmpty: controller.archivedLinks.isEmpty,
            errorMessage: controller.archiveErrorMessage.value,
            errorTitle: 'تعذر تحميل العلاقات المؤرشفة',
            onRetry: () => controller.loadArchivedLinks(refresh: true),
            emptyTitle: 'لا توجد علاقات مؤرشفة',
            emptySubtitle:
                'ستظهر هنا العلاقات التجارية التي تم فك ارتباطها مؤقتاً.',
            emptyIcon: Icons.archive_outlined,
            skeletonCount: 2,
            skeletonHeight: 76,
            isLoadingMore: controller.isLoadingMoreArchive.value,
            hasMore: controller.hasMoreArchive,
            onLoadMore: controller.loadMoreArchivedLinks,
            loadMoreLabel: 'تحميل المزيد من العلاقات',
            itemWidgets: controller.archivedLinks
                .map(
                  (link) => Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _ArchivedLinkCard(
                      controller: controller,
                      link: link,
                    ),
                  ),
                )
                .toList(growable: false),
          ),
          if (controller.canViewDiscounts) ...[
            AppSpacing.vLg,
            LifecycleSectionHeading(
              title: 'الخصومات المؤرشفة',
              icon: Icons.local_offer_outlined,
              count: controller.trashedPackageDiscounts.length,
            ),
            AppSpacing.vSm,
            LifecycleAsyncCollectionSection(
              isLoading: controller.isLoadingTrashedDiscounts.value,
              isEmpty: controller.trashedPackageDiscounts.isEmpty,
              errorMessage: controller.trashedDiscountsErrorMessage.value,
              errorTitle: 'تعذر تحميل الخصومات المؤرشفة',
              onRetry: () =>
                  controller.loadTrashedPackageDiscounts(refresh: true),
              emptyTitle: 'لا توجد خصومات مؤرشفة',
              emptySubtitle: 'ستظهر هنا الخصومات المخصصة التي تم أرشفتها.',
              emptyIcon: Icons.archive_outlined,
              skeletonCount: 2,
              skeletonHeight: 76,
              isLoadingMore: controller.isLoadingMoreTrashedDiscounts.value,
              hasMore: controller.hasMoreTrashedDiscounts,
              onLoadMore: controller.loadMoreTrashedPackageDiscounts,
              loadMoreLabel: 'تحميل المزيد من الخصومات',
              itemWidgets: controller.trashedPackageDiscounts
                  .map(
                    (discount) => Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _ArchivedDiscountCard(
                        controller: controller,
                        discount: discount,
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
        ],
      ),
    );
  }
}

class _ArchivedLinkCard extends StatelessWidget {
  const _ArchivedLinkCard({required this.controller, required this.link});

  final NetworkPosLifecycleController controller;
  final NetworkPosLinkEntity link;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            controller.isNetworkScope
                ? link.displayPosName
                : link.displayNetworkName,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          AppSpacing.vXs,
          CustomCardInfoBar(
            items: [
              CustomCardInfoItem(
                icon: Icons.tag_rounded,
                text: 'العلاقة #${link.networkPosId}',
                isMonospace: true,
                color: colors.onSurfaceVariant,
              ),
              CustomCardInfoItem(
                icon: Icons.calendar_today_outlined,
                text: link.formattedLinkedDate,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
          if (controller.canRestoreLinks) ...[
            AppSpacing.vSm,
            CustomButton.secondary(
              text: 'استعادة العلاقة',
              prefix: Icons.restore_rounded,
              onPressed:
                  controller.restoringLinkIds.contains(link.networkPosId)
                  ? null
                  : () => controller.restoreLink(link),
            ),
          ],
        ],
      ),
    );
  }
}

class _ArchivedDiscountCard extends StatelessWidget {
  const _ArchivedDiscountCard({
    required this.controller,
    required this.discount,
  });

  final NetworkPosLifecycleController controller;
  final PackagePosDiscountEntity discount;

  @override
  Widget build(BuildContext context) {
    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            controller.packageNameFor(discount.packageId),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          AppSpacing.vXs,
          LifecycleDiscountPercentageChips(
            cashDiscount: discount.discountCash,
            creditDiscount: discount.discountCredit,
          ),
          if (controller.canRestoreDiscount) ...[
            AppSpacing.vSm,
            CustomButton.secondary(
              text: 'استعادة الخصم',
              prefix: Icons.restore_rounded,
              onPressed:
                  controller.restoringDiscountIds.contains(discount.discountId)
                  ? null
                  : () => controller.restorePackageDiscount(discount),
            ),
          ],
        ],
      ),
    );
  }
}
