import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_event_entity.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart';
import 'package:netsales/features/commercial/presentation/widgets/lifecycle/lifecycle_shared_widgets.dart';
import 'package:netsales/widgets/badges/custom_chip.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/skeletons/custom_state_skeleton_view.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';

class LifecycleEventsTab extends StatelessWidget {
  const LifecycleEventsTab({super.key, required this.controller});

  final NetworkPosLifecycleController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingEvents.value && controller.events.isEmpty) {
        return const LifecycleTabScrollWrapper(
          children: [
            CustomStateSkeletonView(
              recipe: CustomStateSkeleton(
                layout: CustomStateSkeletonLayout.list,
                itemCount: 4,
                cardHeight: 84,
              ),
            ),
          ],
        );
      }

      if (controller.eventsErrorMessage.value != null &&
          controller.events.isEmpty) {
        return LifecycleTabScrollWrapper(
          onRefresh: () => controller.loadEvents(refresh: true),
          children: [
            CustomErrorState(
              title: 'تعذر تحميل سجل الأحداث',
              subtitle: controller.eventsErrorMessage.value,
              onRetry: () => controller.loadEvents(refresh: true),
            ),
          ],
        );
      }

      if (controller.events.isEmpty) {
        return LifecycleTabScrollWrapper(
          onRefresh: () => controller.loadEvents(refresh: true),
          children: const [
            CustomEmptyState.compact(
              title: 'لا توجد أحداث مسجلة',
              subtitle: 'سيظهر هنا الخط الزمني الكامل لتغييرات العلاقة والاتفاقيات.',
              icon: Icons.timeline_rounded,
            ),
          ],
        );
      }

      return LifecycleTabScrollWrapper(
        onRefresh: () => controller.loadEvents(refresh: true),
        children: [
          LifecycleSectionHeading(
            title: 'الخط الزمني للتدقيق',
            icon: Icons.timeline_rounded,
            count: controller.events.length,
          ),
          AppSpacing.vMd,
          ...List.generate(controller.events.length, (index) {
            final event = controller.events[index];
            final isLast =
                index == controller.events.length - 1 && !controller.hasMoreEvents;
            return _TimelineEventItem(
              controller: controller,
              event: event,
              isLast: isLast,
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
              padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: CustomButton.secondary(
                text: 'تحميل المزيد من الأحداث',
                onPressed: controller.loadMoreEvents,
              ),
            ),
        ],
      );
    });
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
    final accent = switch (tone) {
      SemanticTone.success => colors.success,
      SemanticTone.danger => colors.error,
      SemanticTone.warning => colors.warning,
      _ => colors.primary,
    };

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
                  child: Icon(
                    controller.eventIcon(event.eventType),
                    size: 15,
                    color: accent,
                  ),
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
                          final keyLabel = controller.payloadKeyLabel(entry.key);
                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest
                                  .withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: CustomChip(
                              label: '$keyLabel: ${entry.value}',
                            ),
                          );
                        }).toList(),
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
