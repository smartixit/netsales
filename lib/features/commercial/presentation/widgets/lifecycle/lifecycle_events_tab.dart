import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_event_entity.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart';
import 'package:netsales/features/commercial/presentation/flows/lifecycle_presentation_mapper.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/lifecycle_shared_widgets.dart';
import 'package:netsales/widgets/badges/custom_chip.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class LifecycleEventsTab extends StatelessWidget {
  const LifecycleEventsTab({super.key, required this.controller});

  final NetworkPosLifecycleController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => LifecycleTabScrollWrapper(
        onRefresh: () => controller.loadEvents(refresh: true),
        children: [
          if (controller.events.isNotEmpty) ...[
            LifecycleSectionHeading(
              title: 'الخط الزمني للتدقيق',
              icon: Icons.timeline_rounded,
              count: controller.events.length,
            ),
            AppSpacing.vMd,
          ],
          LifecycleAsyncCollectionSection(
            isLoading: controller.isLoadingEvents.value,
            isEmpty: controller.events.isEmpty,
            errorMessage: controller.eventsErrorMessage.value,
            errorTitle: 'تعذر تحميل سجل الأحداث',
            onRetry: () => controller.loadEvents(refresh: true),
            emptyTitle: 'لا توجد أحداث مسجلة',
            emptySubtitle:
                'سيظهر هنا الخط الزمني الكامل لتغييرات العلاقة والاتفاقيات.',
            emptyIcon: Icons.timeline_rounded,
            skeletonCount: 4,
            skeletonHeight: 84,
            isLoadingMore: controller.isLoadingMoreEvents.value,
            hasMore: controller.hasMoreEvents,
            onLoadMore: controller.loadMoreEvents,
            loadMoreLabel: 'تحميل المزيد من الأحداث',
            itemWidgets: List.generate(controller.events.length, (index) {
              final event = controller.events[index];
              final isLast =
                  index == controller.events.length - 1 &&
                  !controller.hasMoreEvents;
              return _TimelineEventItem(
                controller: controller,
                event: event,
                isLast: isLast,
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _TimelineEventItem extends StatelessWidget {
  const _TimelineEventItem({
    required this.controller,
    required this.event,
    required this.isLast,
  });

  final NetworkPosLifecycleController controller;
  final NetworkPosEventEntity event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = controller.eventTone(event.eventType);
    final accent = LifecyclePresentationMapper.toneColor(context, tone);
    final icon = LifecyclePresentationMapper.eventIcon(event.eventType);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 34,
            child: Column(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: accent.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(icon, size: 15, color: accent),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                      color: colors.outlineVariant.withValues(alpha: 0.65),
                    ),
                  ),
              ],
            ),
          ),
          AppSpacing.hSm,
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.md),
              child: CustomSurfaceCard(
                padding: EdgeInsets.all(AppSpacing.md),
                borderColor: accent.withValues(alpha: 0.22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            controller.eventLabel(event.eventType),
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        AppSpacing.hXs,
                        Text(
                          event.createdAt,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                    if (event.actorName != null &&
                        event.actorName!.isNotEmpty) ...[
                      AppSpacing.vXs,
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 14,
                            color: colors.onSurfaceVariant,
                          ),
                          AppSpacing.hXxs,
                          Text(
                            event.actorName!,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ],
                    if (event.payload.isNotEmpty) ...[
                      AppSpacing.vSm,
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: event.payload.entries.map((entry) {
                          final keyLabel = controller.payloadKeyLabel(
                            entry.key,
                          );
                          return CustomChip(
                            label: '$keyLabel: ${entry.value}',
                          );
                        }).toList(growable: false),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
