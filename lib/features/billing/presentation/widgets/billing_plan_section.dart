import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_cursor_collection_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_dialogs.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_plan_card.dart';

class BillingPlanSection extends StatelessWidget {
  const BillingPlanSection({required this.controller, super.key});

  final BillingController controller;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            top: AppSpacing.lg,
            bottom: AppSpacing.sm,
            start: AppSpacing.xs,
            end: AppSpacing.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'الخطط المتاحة',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                controller.account.value?.defaultCurrency.code ?? '—',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                textDirection: TextDirection.ltr,
              ),
            ],
          ),
        ),
        BillingCursorCollectionSection(
          title: ' ',
          emptyTitle: 'لا توجد خطط متاحة لهذا الحساب',
          page: controller.plansPage,
          itemBuilder: (plan) => BillingPlanCard(
            plan: plan,
            currencyId: controller.account.value?.defaultCurrency.currencyId,
            isMutating: controller.isMutating.value,
            onSelectPrice: (priceId) =>
                BillingDialogs.purchase(controller, priceId),
          ),
          onLoadMore: controller.loadMorePlans,
          loadMoreLabel: 'تحميل المزيد من الخطط',
          filterState: controller.plansFilter,
          onSearchChanged: controller.searchPlans,
          onRefresh: controller.refreshPlans,
          searchHint: 'ابحث باسم الخطة أو رمزها',
        ),
      ],
    );
  }
}
