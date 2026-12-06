import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_agreement_entity.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart';
import 'package:netsales/features/commercial/presentation/flows/network_pos_lifecycle_presentation_coordinator.dart';
import 'package:netsales/widgets/badges/custom_chip.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_card_info_bar.dart';
import 'package:netsales/widgets/cards/custom_page_hero_card.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/skeletons/custom_state_skeleton_view.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';

class NetworkPosLifecycleScreen extends GetView<NetworkPosLifecycleController> {
  const NetworkPosLifecycleScreen({super.key, required this.controllerTag});

  final String controllerTag;

  @override
  String? get tag => controllerTag;

  @override
  Widget build(BuildContext context) {
    final tabs = <Tab>[];
    final views = <Widget>[];
    if (controller.canViewAgreements) {
      tabs.add(
        const Tab(
          icon: Icon(Icons.description_outlined, size: 18),
          text: 'الاتفاقيات',
        ),
      );
      views.add(_LifecycleAgreementsTab(controller: controller));
    }
    if (controller.canViewEvents) {
      tabs.add(
        const Tab(
          icon: Icon(Icons.history_rounded, size: 18),
          text: 'سجل الأحداث',
        ),
      );
      views.add(_LifecycleEventsTab(controller: controller));
    }
    if (controller.canViewCatalog) {
      tabs.add(
        const Tab(
          icon: Icon(Icons.inventory_2_outlined, size: 18),
          text: 'الكتالوج والخصومات',
        ),
      );
      views.add(_LifecycleCatalogTab(controller: controller));
    }
    if (controller.canViewArchive) {
      tabs.add(
        const Tab(
          icon: Icon(Icons.archive_outlined, size: 18),
          text: 'الأرشيف',
        ),
      );
      views.add(_LifecycleArchiveTab(controller: controller));
    }

    return DefaultTabController(
      length: tabs.length,
      child: CustomAppScaffold(
        appBarTitle: 'دورة حياة العلاقة التجارية',
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.sm,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CustomPageHeroCard(
                          title: 'إدارة العلاقة #${controller.networkPosId}',
                          subtitle: controller.relationship == null
                              ? 'الاتفاقيات التجارية وسجل الأحداث والقرارات المرتبطة بالعلاقة.'
                              : '${controller.relationship!.displayNetworkName}  ↔  ${controller.relationship!.displayPosName}',
                          icon: Icons.hub_rounded,
                        ),
                        if (controller.relationship != null) ...[
                          AppSpacing.vSm,
                          CustomSurfaceCard(
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'بيانات العلاقة',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                    CustomStatusBadge(
                                      label: controller.relationship!.isActive
                                          ? 'نشطة'
                                          : 'معطّلة',
                                      tone: controller.relationship!.isActive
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
                                    CustomChip(
                                      label:
                                          'الشبكة: ${controller.relationship!.displayNetworkName}',
                                      icon: Icons.hub_outlined,
                                    ),
                                    CustomChip(
                                      label:
                                          'نقطة البيع: ${controller.relationship!.displayPosName}',
                                      icon: Icons.storefront_outlined,
                                    ),
                                    CustomChip(
                                      label:
                                          'تاريخ الربط: ${controller.relationship!.formattedLinkedDate}',
                                      icon: Icons.calendar_today_outlined,
                                    ),
                                  ],
                                ),
                                if (controller.canViewRelationshipWallet) ...[
                                  AppSpacing.vSm,
                                  CustomButton.secondary(
                                    text:
                                        'دفتر أستاذ العلاقة والالتزامات المالية',
                                    prefix:
                                        Icons.account_balance_wallet_outlined,
                                    onPressed: () => Get.toNamed<void>(
                                      AppRoutes.posWalletStatement,
                                      arguments: {
                                        'network_id': controller.networkId,
                                        'pos_id': controller.posId,
                                      },
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (tabs.isNotEmpty)
              SliverPersistentHeader(
                pinned: true,
                delegate: _PinnedTabBarDelegate(
                  tabs: tabs,
                  backgroundColor: context.colors.surface,
                  borderColor: context.colors.outlineVariant.withValues(
                    alpha: 0.4,
                  ),
                  indicatorColor: context.colors.primary,
                  labelColor: context.colors.onPrimary,
                  unselectedLabelColor: context.colors.onSurfaceVariant,
                  onTabChanged: controller.loadTab,
                ),
              ),
          ],
          body: tabs.isEmpty
              ? const Center(
                  child: CustomEmptyState.compact(
                    title: 'لا تتوفر صلاحية العرض',
                    subtitle:
                        'لا تملك صلاحية لعرض بيانات دورة حياة هذه العلاقة.',
                    icon: Icons.lock_outline_rounded,
                  ),
                )
              : TabBarView(children: views),
        ),
      ),
    );
  }
}

class _PinnedTabBarDelegate extends SliverPersistentHeaderDelegate {
  const _PinnedTabBarDelegate({
    required this.tabs,
    required this.backgroundColor,
    required this.borderColor,
    required this.indicatorColor,
    required this.labelColor,
    required this.unselectedLabelColor,
    required this.onTabChanged,
  });

  final List<Tab> tabs;
  final Color backgroundColor;
  final Color borderColor;
  final Color indicatorColor;
  final Color labelColor;
  final Color unselectedLabelColor;
  final ValueChanged<int> onTabChanged;

  @override
  double get minExtent => 64;

  @override
  double get maxExtent => 64;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => Container(
    color: backgroundColor,
    alignment: Alignment.center,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Container(
          margin: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerLow,
            borderRadius: AppRadius.lgRadius,
            border: Border.all(color: borderColor),
          ),
          child: TabBar(
            onTap: onTabChanged,
            tabs: tabs,
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            dividerColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: BoxDecoration(
              color: indicatorColor,
              borderRadius: AppRadius.mdRadius,
            ),
            labelColor: labelColor,
            unselectedLabelColor: unselectedLabelColor,
            labelPadding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            labelStyle: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    ),
  );

  @override
  bool shouldRebuild(covariant _PinnedTabBarDelegate oldDelegate) =>
      oldDelegate.tabs != tabs ||
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate.indicatorColor != indicatorColor;
}

class _LifecycleTabScrollWrapper extends StatelessWidget {
  const _LifecycleTabScrollWrapper({required this.children, this.onRefresh});

  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final list = ListView(
      padding: EdgeInsets.all(AppSpacing.md),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ],
    );
    if (onRefresh == null) return list;
    return RefreshIndicator(onRefresh: onRefresh!, child: list);
  }
}

class _LifecycleAgreementsTab extends StatelessWidget {
  const _LifecycleAgreementsTab({required this.controller});

  final NetworkPosLifecycleController controller;

  @override
  Widget build(BuildContext context) {
    final lifecyclePresentation =
        NetworkPosLifecyclePresentationCoordinator(controller);
    return Obx(() {
      if (controller.isLoadingAgreements.value &&
          controller.agreements.isEmpty) {
        return const CustomStateView.loading();
      }
      if (controller.errorMessage.value != null &&
          controller.agreements.isEmpty) {
        return CustomErrorState(
          title: 'تعذر تحميل الاتفاقيات',
          subtitle: controller.errorMessage.value,
          onRetry: () => controller.loadAgreements(refresh: true),
        );
      }
      return _LifecycleTabScrollWrapper(
        onRefresh: () => controller.loadAgreements(refresh: true),
        children: [
          if (controller.canManageAgreements) ...[
            CustomButton.primary(
              text: 'إنشاء مسودة اتفاقية',
              prefix: Icons.add_rounded,
              onPressed: controller.isSaving.value
                  ? null
                  : lifecyclePresentation.openDraftEditor,
            ),
            AppSpacing.vMd,
          ],
          if (controller.agreements.isEmpty)
            const CustomEmptyState(
              title: 'لا توجد اتفاقيات بعد',
              subtitle:
                  'أنشئ مسودة الاتفاقية الأولى لتوثيق الشروط التجارية بين الشبكة ونقطة البيع.',
              icon: Icons.description_outlined,
            ),
          ...controller.agreements.map(
            (agreement) => _LifecycleAgreementCard(
              controller: controller,
              agreement: agreement,
            ),
          ),
          if (controller.isLoadingMoreAgreements.value)
            const CustomStateSkeletonView(
              recipe: CustomStateSkeleton(
                layout: CustomStateSkeletonLayout.list,
                itemCount: 2,
                cardHeight: 92,
              ),
            )
          else if (controller.hasMoreAgreements)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: CustomButton.secondary(
                text: 'تحميل المزيد',
                onPressed: controller.loadMoreAgreements,
              ),
            ),
        ],
      );
    });
  }
}

class _LifecycleAgreementCard extends StatelessWidget {
  const _LifecycleAgreementCard({
    required this.controller,
    required this.agreement,
  });

  final NetworkPosLifecycleController controller;
  final NetworkPosAgreementEntity agreement;

  @override
  Widget build(BuildContext context) {
    final lifecyclePresentation =
        NetworkPosLifecyclePresentationCoordinator(controller);
    final statusLabel = switch (agreement.validityState) {
      'EXPIRED' => 'منتهية الصلاحية',
      'SCHEDULED' => 'مجدولة',
      'EFFECTIVE' => 'سارية',
      _ => switch (agreement.status) {
        'DRAFT' => 'مسودة',
        'ACTIVE' => 'نشطة',
        'TERMINATED' => 'منتهية',
        'EXPIRED' => 'منتهية الصلاحية',
        _ => agreement.status,
      },
    };
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md),
      child: CustomSurfaceCard(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    agreement.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                AppSpacing.hSm,
                CustomChip(label: 'الإصدار ${agreement.version}'),
              ],
            ),
            AppSpacing.vSm,
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                CustomStatusBadge(
                  label: statusLabel,
                  tone:
                      agreement.validityState == 'EXPIRED' ||
                          agreement.status == 'TERMINATED'
                      ? SemanticTone.danger
                      : agreement.status == 'ACTIVE'
                      ? SemanticTone.success
                      : SemanticTone.warning,
                  isCompact: true,
                ),
                if (agreement.reference?.isNotEmpty == true)
                  CustomChip(
                    label: 'المرجع: ${agreement.reference}',
                    icon: Icons.tag_rounded,
                  ),
              ],
            ),
            AppSpacing.vSm,
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLowest,
                borderRadius: AppRadius.mdRadius,
                border: Border.all(
                  color: context.colors.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                agreement.terms,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            if (agreement.startsAt != null || agreement.endsAt != null) ...[
              AppSpacing.vSm,
              CustomCardInfoBar(
                items: [
                  CustomCardInfoItem(
                    icon: Icons.date_range_outlined,
                    text:
                        'السريان: ${agreement.startsAt ?? 'مفتوح'} — ${agreement.endsAt ?? 'مفتوح'}',
                    color: context.colors.onSurfaceVariant,
                  ),
                ],
              ),
            ],
            if (agreement.isDraft && controller.canManageAgreements) ...[
              AppSpacing.vMd,
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  CustomButton.secondary(
                    text: 'تعديل المسودة',
                    prefix: Icons.edit_outlined,
                    onPressed: () =>
                        lifecyclePresentation.openDraftEditor(
                          agreement: agreement,
                        ),
                  ),
                  CustomButton.primary(
                    text: 'اعتماد',
                    prefix: Icons.verified_outlined,
                    onPressed: () => lifecyclePresentation.activate(agreement),
                  ),
                ],
              ),
            ] else if (agreement.isActive &&
                agreement.validityState != 'EXPIRED' &&
                controller.canManageAgreements) ...[
              AppSpacing.vMd,
              CustomButton.secondary(
                text: 'إنهاء الاتفاقية',
                prefix: Icons.stop_circle_outlined,
                onPressed: () => lifecyclePresentation.terminate(agreement),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LifecycleEventsTab extends StatelessWidget {
  const _LifecycleEventsTab({required this.controller});

  final NetworkPosLifecycleController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingEvents.value && controller.events.isEmpty) {
        return const CustomStateView.loading();
      }
      if (controller.eventsErrorMessage.value != null &&
          controller.events.isEmpty) {
        return CustomErrorState(
          title: 'تعذر تحميل سجل الأحداث',
          subtitle: controller.eventsErrorMessage.value,
          onRetry: () => controller.loadEvents(refresh: true),
        );
      }
      return _LifecycleTabScrollWrapper(
        onRefresh: () => controller.loadEvents(refresh: true),
        children: [
          if (controller.events.isEmpty)
            const CustomEmptyState(
              title: 'لا توجد أحداث مسجلة',
              subtitle:
                  'ستظهر هنا عمليات الإنشاء والتفعيل والأرشفة والاستعادة وتغييرات الاتفاقيات.',
              icon: Icons.history_rounded,
            ),
          ...controller.events.map((event) {
            final toneColor = _eventToneColor(context, event.eventType);
            return Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.sm),
              child: CustomSurfaceCard(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: toneColor.withValues(alpha: 0.12),
                        borderRadius: AppRadius.mdRadius,
                      ),
                      child: Icon(
                        Icons.timeline_rounded,
                        size: 18,
                        color: toneColor,
                      ),
                    ),
                    AppSpacing.hSm,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _eventLabel(event.eventType),
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          AppSpacing.vXxs,
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xxs,
                            children: [
                              if (event.actorName != null)
                                CustomChip(
                                  label: 'بواسطة: ${event.actorName}',
                                  icon: Icons.person_outline_rounded,
                                ),
                              CustomChip(
                                label: event.createdAt,
                                icon: Icons.schedule_rounded,
                              ),
                            ],
                          ),
                          if (event.payload.isNotEmpty) ...[
                            AppSpacing.vXs,
                            Text(
                              event.payload.entries
                                  .map(
                                    (entry) => '${entry.key}: ${entry.value}',
                                  )
                                  .join(' • '),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: context.colors.onSurfaceVariant,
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
          }),
          if (controller.isLoadingMoreEvents.value)
            const CustomStateSkeletonView(
              recipe: CustomStateSkeleton(
                layout: CustomStateSkeletonLayout.list,
                itemCount: 2,
                cardHeight: 76,
              ),
            )
          else if (controller.hasMoreEvents)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: CustomButton.secondary(
                text: 'تحميل المزيد',
                onPressed: controller.loadMoreEvents,
              ),
            ),
        ],
      );
    });
  }

  Color _eventToneColor(BuildContext context, String type) {
    if (type.contains('ACTIVATED') || type.contains('RESTORED')) {
      return context.colors.success;
    }
    if (type.contains('TERMINATED') ||
        type.contains('DEACTIVATED') ||
        type.contains('EXPIRED') ||
        type.contains('DELETE')) {
      return context.colors.error;
    }
    if (type.contains('ARCHIVED')) {
      return context.colors.warning;
    }
    return context.colors.primary;
  }

  String _eventLabel(String type) => switch (type) {
    'CREATED' => 'إنشاء العلاقة',
    'ACTIVATED' => 'تفعيل العلاقة',
    'DEACTIVATED' => 'تعطيل العلاقة',
    'ARCHIVED' => 'أرشفة العلاقة',
    'RESTORED' => 'استعادة العلاقة',
    'AGREEMENT_DRAFT_CREATED' => 'إنشاء مسودة اتفاقية',
    'AGREEMENT_DRAFT_UPDATED' => 'تحديث مسودة اتفاقية',
    'AGREEMENT_ACTIVATED' => 'اعتماد اتفاقية',
    'AGREEMENT_TERMINATED' => 'إنهاء اتفاقية',
    'AGREEMENT_EXPIRED' => 'انتهاء صلاحية الاتفاقية',
    'DISCOUNT_CREATED' => 'إنشاء خصم مخصص لباقة',
    'DISCOUNT_UPDATED' => 'تعديل خصم مخصص',
    'DISCOUNT_ACTIVATED' => 'تفعيل خصم مخصص',
    'DISCOUNT_DEACTIVATED' => 'تعطيل خصم مخصص',
    'DISCOUNT_ARCHIVED' => 'أرشفة خصم مخصص',
    'DISCOUNT_RESTORED' => 'استعادة خصم مخصص',
    'DISCOUNT_FORCE_DELETED' => 'حذف خصم مخصص نهائياً',
    _ => type,
  };
}

class _LifecycleCatalogTab extends StatelessWidget {
  const _LifecycleCatalogTab({required this.controller});

  final NetworkPosLifecycleController controller;

  @override
  Widget build(BuildContext context) {
    final lifecyclePresentation =
        NetworkPosLifecyclePresentationCoordinator(controller);
    return Obx(
      () => _LifecycleTabScrollWrapper(
        children: [
          if (controller.canViewPackageCatalog) ...[
            const _SectionHeading(
              title: 'كتالوج الشبكة المتاح',
              icon: Icons.inventory_2_outlined,
            ),
            AppSpacing.vSm,
            if (controller.isLoadingPackages.value &&
                controller.packages.isEmpty)
              const CustomStateSkeletonView(
                recipe: CustomStateSkeleton(
                  layout: CustomStateSkeletonLayout.list,
                  itemCount: 3,
                  cardHeight: 108,
                ),
              ),
            if (controller.packagesErrorMessage.value != null &&
                controller.packages.isEmpty)
              CustomErrorState(
                title: 'تعذر تحميل كتالوج الشبكة',
                subtitle: controller.packagesErrorMessage.value,
                onRetry: controller.loadPackages,
              ),
            if (!controller.isLoadingPackages.value &&
                controller.packages.isEmpty &&
                controller.packagesErrorMessage.value == null)
              const CustomEmptyState.compact(
                title: 'لا توجد باقات متاحة',
                subtitle: 'لا توجد باقات نشطة في كتالوج الشبكة حالياً.',
                icon: Icons.inventory_2_outlined,
              ),
            ...controller.packages.map(
              (package) => Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                child: CustomSurfaceCard(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              package.packageName,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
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
                          CustomChip(
                            label: 'الكروت: ${package.packageVoucherCount}',
                          ),
                          CustomChip(
                            label:
                                'السعر الأساسي: ${AmountFormatter.formatValue(package.packageVoucherPrice)} ر.ي',
                          ),
                        ],
                      ),
                      AppSpacing.vSm,
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          CustomChip(
                            label:
                                'خصم نقداً: ${AmountFormatter.formatValue(package.packageDefaultCashDiscount)}%',
                          ),
                          CustomChip(
                            label:
                                'خصم آجلاً: ${AmountFormatter.formatValue(package.packageDefaultCreditDiscount)}%',
                          ),
                        ],
                      ),
                      AppSpacing.vSm,
                      CustomCardInfoBar(
                        items: [
                          CustomCardInfoItem(
                            icon: Icons.payments_outlined,
                            text:
                                'نقداً: ${AmountFormatter.formatValue(package.effectiveCashPrice)} ر.ي',
                            color: context.colors.primary,
                          ),
                          CustomCardInfoItem(
                            icon: Icons.credit_score_outlined,
                            text:
                                'آجلاً: ${AmountFormatter.formatValue(package.effectiveCreditPrice)} ر.ي',
                            color: context.colors.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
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
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: CustomButton.secondary(
                  text: 'تحميل المزيد من الباقات',
                  onPressed: controller.loadMorePackages,
                ),
              ),
          ],
          if (controller.canViewDiscounts) ...[
            AppSpacing.vLg,
            const _SectionHeading(
              title: 'الخصومات المخصصة لهذه العلاقة',
              icon: Icons.local_offer_outlined,
            ),
            AppSpacing.vSm,
            if (controller.discountsErrorMessage.value != null &&
                controller.packageDiscounts.isEmpty)
              CustomErrorState(
                title: 'تعذر تحميل خصومات العلاقة',
                subtitle: controller.discountsErrorMessage.value,
                onRetry: () => controller.loadPackageDiscounts(refresh: true),
              ),
            if (controller.canCreateDiscount) ...[
              CustomButton.primary(
                text: 'تخصيص خصم لباقة',
                prefix: Icons.add_rounded,
                onPressed:
                    controller.isSavingDiscount.value ||
                        controller.isLoadingPackages.value ||
                        controller.packages.isEmpty
                    ? null
                    : lifecyclePresentation.openDiscountEditor,
              ),
              AppSpacing.vSm,
            ],
            if (controller.packageDiscounts.isEmpty &&
                controller.discountsErrorMessage.value == null)
              const CustomEmptyState.compact(
                title: 'لا توجد خصومات مخصصة',
                subtitle:
                    'يمكن إنشاء خصم خاص لهذه العلاقة دون تغيير أسعار الباقة العامة أو خصومات العلاقات الأخرى.',
                icon: Icons.local_offer_outlined,
              ),
            ...controller.packageDiscounts.map(
              (discount) => Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.md),
                child: CustomSurfaceCard(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.local_offer_outlined,
                            size: 18,
                            color: context.colors.primary,
                          ),
                          AppSpacing.hSm,
                          Expanded(
                            child: Text(
                              controller.packageNameFor(discount.packageId),
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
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
                            label: switch (discount.validityState.wireValue) {
                              'EFFECTIVE' => 'ساري الآن',
                              'SCHEDULED' => 'مجدول',
                              'EXPIRED' => 'منتهي',
                              'DISABLED' => 'معطّل',
                              _ => 'غير محدد',
                            },
                            tone: switch (discount.validityState.wireValue) {
                              'EFFECTIVE' => SemanticTone.success,
                              'SCHEDULED' => SemanticTone.warning,
                              'EXPIRED' => SemanticTone.danger,
                              _ => SemanticTone.neutral,
                            },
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
                            color: context.colors.primary,
                          ),
                          CustomCardInfoItem(
                            icon: Icons.credit_score_outlined,
                            text: discount.creditPrice == null
                                ? 'آجل: غير متاح'
                                : 'آجل: ${AmountFormatter.formatValue(discount.creditPrice!)} ر.ي',
                            color: context.colors.onSurfaceVariant,
                          ),
                        ],
                      ),
                      if (discount.startDate != null ||
                          discount.endDate != null) ...[
                        AppSpacing.vXs,
                        Text(
                          'السريان: ${discount.startDate?.toString() ?? 'فوري'} — ${discount.displayEndDate ?? 'مفتوح'}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: context.colors.onSurfaceVariant,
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
                                    : () => lifecyclePresentation.openDiscountEditor(
                                        discount: discount,
                                      ),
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
                                    : () => lifecyclePresentation.deleteDiscount(
                                      discount,
                                    ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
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
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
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

class _LifecycleArchiveTab extends StatelessWidget {
  const _LifecycleArchiveTab({required this.controller});

  final NetworkPosLifecycleController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _LifecycleTabScrollWrapper(
        onRefresh: () => controller.loadArchivedLinks(refresh: true),
        children: [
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
            ),
          ...controller.archivedLinks.map(
            (link) => Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.sm),
              child: CustomSurfaceCard(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.isNetworkScope
                          ? link.displayPosName
                          : link.displayNetworkName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    AppSpacing.vXs,
                    CustomCardInfoBar(
                      items: [
                        CustomCardInfoItem(
                          icon: Icons.tag_rounded,
                          text: 'العلاقة #${link.networkPosId}',
                          isMonospace: true,
                          color: context.colors.onSurfaceVariant,
                        ),
                        CustomCardInfoItem(
                          icon: Icons.calendar_today_outlined,
                          text: link.formattedLinkedDate,
                          color: context.colors.onSurfaceVariant,
                        ),
                      ],
                    ),
                    if (controller.canRestoreLinks) ...[
                      AppSpacing.vSm,
                      CustomButton.secondary(
                        text: 'استعادة العلاقة',
                        prefix: Icons.restore_rounded,
                        onPressed:
                            controller.restoringLinkIds.contains(
                              link.networkPosId,
                            )
                            ? null
                            : () => controller.restoreLink(link),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (controller.canViewDiscounts) ...[
            AppSpacing.vLg,
            const _SectionHeading(
              title: 'الخصومات المؤرشفة',
              icon: Icons.archive_outlined,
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
              ),
            ...controller.trashedPackageDiscounts.map(
              (discount) => Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                child: CustomSurfaceCard(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.packageNameFor(discount.packageId),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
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
                              controller.restoringDiscountIds.contains(
                                discount.discountId,
                              )
                              ? null
                              : () => controller.restorePackageDiscount(discount),
                        ),
                      ],
                    ],
                  ),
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
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: CustomButton.secondary(
                  text: 'تحميل المزيد من الخصومات',
                  onPressed: controller.loadMoreTrashedPackageDiscounts,
                ),
              ),
          ],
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
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: CustomButton.secondary(
                text: 'تحميل المزيد',
                onPressed: controller.loadMoreArchivedLinks,
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 18, color: context.colors.primary),
      AppSpacing.hXs,
      Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    ],
  );
}
