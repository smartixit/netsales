import 'package:flutter/material.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_cursor_collection_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_dialogs.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_plan_card.dart';

class BillingPlanSection extends StatelessWidget {
  const BillingPlanSection({required this.controller, super.key});

  final BillingController controller;

  @override
  Widget build(BuildContext context) {
    final currencyCode = controller.account.value?.defaultCurrency.code;

    return BillingCursorCollectionSection(
      title: currencyCode == null
          ? 'الخطط المتاحة'
          : 'الخطط المتاحة · $currencyCode',
      emptyTitle: 'لا توجد خطط متاحة لهذا الحساب',
      page: controller.plansPage,
      itemBuilder: (plan) => BillingPlanCard(
        plan: plan,
        currencyId: controller.account.value?.defaultCurrency.currencyId,
        isMutating: controller.isMutating.value,
        onSelectPrice: (priceId) => BillingDialogs.purchase(controller, priceId),
      ),
      onLoadMore: controller.loadMorePlans,
      loadMoreLabel: 'تحميل المزيد من الخطط',
      filterState: controller.plansFilter,
      onSearchChanged: controller.searchPlans,
      onRefresh: controller.refreshPlans,
      searchHint: 'ابحث باسم الخطة أو رمزها',
    );
  }
}
