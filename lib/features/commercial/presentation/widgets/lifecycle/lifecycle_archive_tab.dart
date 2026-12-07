import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/features/catalog/domain/entities/package_pos_discount_entity.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/lifecycle_shared_widgets.dart';
import 'package:netsales/widgets/badges/custom_chip.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_card_info_bar.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/skeletons/custom_state_skeleton_view.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';

class LifecycleArchiveTab extends StatelessWidget {
  const LifecycleArchiveTab({super.key, required this.controller});

  final NetworkPosLifecycleController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => LifecycleTabScrollWrapper(
        onRefresh: () async {
          final requests = <Future<void>>[
            controller.loadArchivedLinks(refresh: true),
          ];
          if (controller.canViewDiscounts) {
            requests.add(controller.loadTrashedPackageDiscounts(refresh: true));
          }
          await Future.wait(requests);
        },
        children: [
          LifecycleSectionHeading(
            title: 'العلاقات المؤرشفة',
            icon: Icons.archive_outlined,
            count: controller.archivedLinks.length,
          ),
          AppSpacing.vSm,
          if (controller.isLoadingArchive.value &&
              controller.archivedLinks.isEmpty)
            const CustomStateSkeletonView(
              recipe: CustomStateSkeleton(
                layout: CustomStateSkeletonLayout.list,
                itemCount: 2,
                cardHeight: 76,
              ),
            )
          else if (controller.archiveErrorMessage.value != null &&
              controller.archivedLinks.isEmpty)
            CustomErrorState(
              title: 'تعذر تحميل العلاقات المؤرشفة',
              subtitle: controller.archiveErrorMessage.value,
              onRetry: () => controller.loadArchivedLinks(refresh: true),
            )
          else if (controller.archivedLinks.isEmpty)
            const CustomEmptyState.compact(
              title: 'لا توجد علاقات مؤرشفة',
              subtitle: 'ستظهر هنا العلاقات التجارية التي تم فك ارتباطها مؤقتاً.',
              icon: Icons.archive_outlined,
            )
          else
            ...controller.archivedLinks.map(
              (link) => Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                child: _ArchivedLinkCard(controller: controller, link: link),
              ),
            ),
          if (controller.isLoadingMoreArchive.value)
            const CustomStateSkeletonView(
              recipe: CustomStateSkeleton(
                layout: CustomStateSkeletonLayout.list,
                itemCount: 2,
                cardHeight: 76,
              ),
            )
          else if (controller.hasMoreArchive)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: CustomButton.secondary(
                text: 'تحميل المزيد من العلاقات',
                onPressed: controller.loadMoreArchivedLinks,
              ),
            ),
          if (controller.canViewDiscounts) ...[
            AppSpacing.vLg,
            LifecycleSectionHeading(
              title: 'الخصومات المؤرشفة',
              icon: Icons.local_offer_outlined,
              count: controller.trashedPackageDiscounts.length,
            ),
            AppSpacing.vSm,
            if (controller.isLoadingTrashedDiscounts.value &&
                controller.trashedPackageDiscounts.isEmpty)
              const CustomStateSkeletonView(
                recipe: CustomStateSkeleton(
                  layout: CustomStateSkeletonLayout.list,
                  itemCount: 2,
                  cardHeight: 76,
                ),
              )
            else if (controller.trashedDiscountsErrorMessage.value != null &&
                controller.trashedPackageDiscounts.isEmpty)
              CustomErrorState(
                title: 'تعذر تحميل الخصومات المؤرشفة',
                subtitle: controller.trashedDiscountsErrorMessage.value,
                onRetry: () =>
                    controller.loadTrashedPackageDiscounts(refresh: true),
              )
            else if (controller.trashedPackageDiscounts.isEmpty)
              const CustomEmptyState.compact(
                title: 'لا توجد خصومات مؤرشفة',
                subtitle: 'ستظهر هنا الخصومات المخصصة التي تم أرشفتها.',
                icon: Icons.archive_outlined,
              )
            else
              ...controller.trashedPackageDiscounts.map(
                (discount) => Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _ArchivedDiscountCard(
                    controller: controller,
                    discount: discount,
                  ),
                ),
              ),
            if (controller.isLoadingMoreTrashedDiscounts.value)
              const CustomStateSkeletonView(
                recipe: CustomStateSkeleton(
                  layout: CustomStateSkeletonLayout.list,
                  itemCount: 1,
                  cardHeight: 76,
                ),
              )
            else if (controller.hasMoreTrashedDiscounts)
              Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: CustomButton.secondary(
                  text: 'تحميل المزيد من الخصومات',
                  onPressed: controller.loadMoreTrashedPackageDiscounts,
                ),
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
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              CustomChip(
                label:
                    'خصم نقدي: ${AmountFormatter.formatValue(discount.discountCash)}%',
              ),
              CustomChip(
                label:
                    'خصم آجل: ${AmountFormatter.formatValue(discount.discountCredit)}%',
              ),
            ],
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
