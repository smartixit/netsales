import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/features/catalog/domain/entities/package_entity.dart';
import 'package:netsales/features/catalog/domain/entities/package_pos_discount_entity.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart';
import 'package:netsales/features/commercial/presentation/flows/network_pos_lifecycle_presentation_coordinator.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/lifecycle_shared_widgets.dart';
import 'package:netsales/widgets/badges/custom_chip.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_card_info_bar.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/skeletons/custom_state_skeleton_view.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';

class LifecycleCatalogTab extends StatelessWidget {
  const LifecycleCatalogTab({super.key, required this.controller});

  final NetworkPosLifecycleController controller;

  @override
  Widget build(BuildContext context) {
    final coordinator = NetworkPosLifecyclePresentationCoordinator(controller);

    return Obx(
      () => LifecycleTabScrollWrapper(
        onRefresh: () async {
          final requests = <Future<void>>[];
          if (controller.canViewPackageCatalog) {
            requests.add(controller.loadPackages());
          }
          if (controller.canViewDiscounts) {
            requests.add(controller.loadPackageDiscounts(refresh: true));
          }
          await Future.wait(requests);
        },
        children: [
          if (controller.canViewPackageCatalog) ...[
            LifecycleSectionHeading(
              title: 'كتالوج الشبكة المتاح',
              icon: Icons.inventory_2_outlined,
              count: controller.packages.length,
            ),
            AppSpacing.vSm,
            if (controller.isLoadingPackages.value &&
                controller.packages.isEmpty)
              const CustomStateSkeletonView(
                recipe: CustomStateSkeleton(
                  layout: CustomStateSkeletonLayout.list,
                  itemCount: 3,
                  cardHeight: 112,
                ),
              )
            else if (controller.packagesErrorMessage.value != null &&
                controller.packages.isEmpty)
              CustomErrorState(
                title: 'تعذر تحميل كتالوج الشبكة',
                subtitle: controller.packagesErrorMessage.value,
                onRetry: controller.loadPackages,
              )
            else if (controller.packages.isEmpty)
              const CustomEmptyState.compact(
                title: 'لا توجد باقات متاحة',
                subtitle: 'لا توجد باقات نشطة في كتالوج الشبكة حالياً.',
                icon: Icons.inventory_2_outlined,
              )
            else
              ...controller.packages.map(
                (package) => Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _CatalogPackageCard(package: package),
                ),
              ),
            if (controller.isLoadingMorePackages.value)
              const CustomStateSkeletonView(
                recipe: CustomStateSkeleton(
                  layout: CustomStateSkeletonLayout.list,
                  itemCount: 2,
                  cardHeight: 108,
                ),
              )
            else if (controller.hasMorePackages)
              Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: CustomButton.secondary(
                  text: 'تحميل المزيد من الباقات',
                  onPressed: controller.loadMorePackages,
                ),
              ),
          ],
          if (controller.canViewDiscounts) ...[
            AppSpacing.vLg,
            LifecycleSectionHeading(
              title: 'الخصومات المخصصة لهذه العلاقة',
              icon: Icons.local_offer_outlined,
              count: controller.packageDiscounts.length,
            ),
            AppSpacing.vSm,
            if (controller.canCreateDiscount) ...[
              CustomButton.primary(
                text: 'تخصيص خصم لباقة',
                prefix: Icons.add_rounded,
                onPressed:
                    controller.isSavingDiscount.value ||
                        controller.isLoadingPackages.value ||
                        controller.packages.isEmpty
                    ? null
                    : coordinator.openDiscountEditor,
              ),
              AppSpacing.vSm,
            ],
            if (controller.discountsErrorMessage.value != null &&
                controller.packageDiscounts.isEmpty)
              CustomErrorState(
                title: 'تعذر تحميل خصومات العلاقة',
                subtitle: controller.discountsErrorMessage.value,
                onRetry: () => controller.loadPackageDiscounts(refresh: true),
              )
            else if (controller.packageDiscounts.isEmpty)
              const CustomEmptyState.compact(
                title: 'لا توجد خصومات مخصصة',
                subtitle:
                    'يمكن إنشاء خصم خاص لهذه العلاقة دون تغيير أسعار الباقة العامة أو خصومات العلاقات الأخرى.',
                icon: Icons.local_offer_outlined,
              )
            else
              ...controller.packageDiscounts.map(
                (discount) => Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.md),
                  child: _CustomDiscountCard(
                    controller: controller,
                    coordinator: coordinator,
                    discount: discount,
                  ),
                ),
              ),
            if (controller.isLoadingMoreDiscounts.value)
              const CustomStateSkeletonView(
                recipe: CustomStateSkeleton(
                  layout: CustomStateSkeletonLayout.list,
                  itemCount: 2,
                  cardHeight: 76,
                ),
              )
            else if (controller.hasMorePackageDiscounts)
              Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: CustomButton.secondary(
                  text: 'تحميل المزيد',
                  onPressed: controller.loadMorePackageDiscounts,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _CatalogPackageCard extends StatelessWidget {
  const _CatalogPackageCard({required this.package});

  final PackageEntity package;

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
              Expanded(
                child: Text(
                  package.packageName,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              AppSpacing.hXs,
              CustomStatusBadge(
                label: package.isActive ? 'متاحة' : 'غير متاحة',
                tone: package.isActive
                    ? SemanticTone.success
                    : SemanticTone.neutral,
                isCompact: true,
              ),
            ],
          ),
          AppSpacing.vXs,
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              CustomChip(label: 'الباقة #${package.packageId}'),
              CustomChip(label: 'الكروت: ${package.packageVoucherCount}'),
              CustomChip(
                label:
                    'الأساسي: ${AmountFormatter.formatValue(package.packageVoucherPrice)} ر.ي',
              ),
            ],
          ),
          AppSpacing.vSm,
          Row(
            children: [
              Expanded(
                child: _PriceComparisonTile(
                  icon: Icons.payments_outlined,
                  label:
                      'نقداً (خصم ${AmountFormatter.formatValue(package.packageDefaultCashDiscount)}%)',
                  price:
                      '${AmountFormatter.formatValue(package.effectiveCashPrice)} ر.ي',
                  accentColor: colors.primary,
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: _PriceComparisonTile(
                  icon: Icons.credit_score_outlined,
                  label:
                      'آجلاً (خصم ${AmountFormatter.formatValue(package.packageDefaultCreditDiscount)}%)',
                  price:
                      '${AmountFormatter.formatValue(package.effectiveCreditPrice)} ر.ي',
                  accentColor: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriceComparisonTile extends StatelessWidget {
  const _PriceComparisonTile({
    required this.icon,
    required this.label,
    required this.price,
    required this.accentColor,
  });

  final IconData icon;
  final String label;
  final String price;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: accentColor.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: accentColor),
              AppSpacing.hXxs,
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.vXxs,
          Text(
            price,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomDiscountCard extends StatelessWidget {
  const _CustomDiscountCard({
    required this.controller,
    required this.coordinator,
    required this.discount,
  });

  final NetworkPosLifecycleController controller;
  final NetworkPosLifecyclePresentationCoordinator coordinator;
  final PackagePosDiscountEntity discount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final validityCode = discount.validityState.wireValue;
    final isEffective = validityCode == 'EFFECTIVE';

    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.md),
      borderColor: isEffective
          ? colors.success.withValues(alpha: 0.45)
          : colors.outlineVariant.withValues(alpha: 0.65),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: (isEffective ? colors.success : colors.primary)
                      .withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  Icons.local_offer_outlined,
                  size: 17,
                  color: isEffective ? colors.success : colors.primary,
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: Text(
                  controller.packageNameFor(discount.packageId),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              CustomStatusBadge(
                label: discount.isEnabled ? 'مفعّل' : 'معطّل',
                tone: discount.isEnabled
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
            children: [
              CustomStatusBadge(
                label: controller.discountValidityLabel(validityCode),
                tone: controller.discountValidityTone(validityCode),
                isCompact: true,
              ),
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
          AppSpacing.vSm,
          CustomCardInfoBar(
            items: [
              CustomCardInfoItem(
                icon: Icons.payments_outlined,
                text: discount.cashPrice == null
                    ? 'نقدي: غير متاح'
                    : 'نقدي: ${AmountFormatter.formatValue(discount.cashPrice!)} ر.ي',
                color: colors.primary,
              ),
              CustomCardInfoItem(
                icon: Icons.credit_score_outlined,
                text: discount.creditPrice == null
                    ? 'آجل: غير متاح'
                    : 'آجل: ${AmountFormatter.formatValue(discount.creditPrice!)} ر.ي',
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
          if (discount.startDate != null || discount.endDate != null) ...[
            AppSpacing.vXs,
            Text(
              'السريان: ${discount.startDate?.toString() ?? 'فوري'} — ${discount.displayEndDate ?? 'مفتوح'}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
          if (controller.canEditDiscount ||
              controller.canToggleDiscount ||
              controller.canDeleteDiscount) ...[
            AppSpacing.vMd,
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                if (controller.canEditDiscount)
                  CustomButton.secondary(
                    text: 'تعديل',
                    prefix: Icons.edit_outlined,
                    onPressed: controller.isSavingDiscount.value
                        ? null
                        : () =>
                              coordinator.openDiscountEditor(discount: discount),
                  ),
                if (controller.canToggleDiscount)
                  CustomButton.secondary(
                    text: discount.isEnabled ? 'تعطيل' : 'تفعيل',
                    prefix: discount.isEnabled
                        ? Icons.pause_circle_outline
                        : Icons.play_circle_outline,
                    onPressed: controller.isSavingDiscount.value
                        ? null
                        : () => controller.toggleDiscount(discount),
                  ),
                if (controller.canDeleteDiscount)
                  CustomButton.secondary(
                    text: 'حذف',
                    prefix: Icons.delete_outline,
                    onPressed: controller.isSavingDiscount.value
                        ? null
                        : () => coordinator.deleteDiscount(discount),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
