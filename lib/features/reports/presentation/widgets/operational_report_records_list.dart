import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/features/reports/presentation/controllers/operational_reports_controller.dart';
import 'package:netsales/features/reports/presentation/widgets/operational_report_record_card.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/lists/custom_cursor_load_more.dart';

class OperationalReportRecordsList extends StatelessWidget {
  const OperationalReportRecordsList({required this.controller, super.key});

  final OperationalReportsController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.requiresPosSelection) {
        return const CustomEmptyState.compact(
          title: 'حدد نقطة بيع',
          subtitle: 'كشف محفظة نقطة البيع يتطلب اختيار نقطة البيع أولاً.',
          icon: Icons.storefront_outlined,
        );
      }

      if (controller.isLoading.value && controller.reports.isEmpty) {
        return const CustomStateView.loading(
          presentation: CustomStatePresentation.skeletonOnly,
          skeleton: CustomStateSkeleton(
            layout: CustomStateSkeletonLayout.list,
            itemCount: 5,
            cardHeight: 112,
          ),
        );
      }

      if (controller.errorMessage.value != null && controller.reports.isEmpty) {
        return CustomErrorState.compact(
          title: 'تعذر تحميل التقرير',
          subtitle: controller.errorMessage.value,
          onRetry: () => controller.loadReport(refresh: true),
        );
      }

      if (controller.reports.isEmpty) {
        return const CustomEmptyState.compact(
          title: 'لا توجد سجلات مطابقة',
          subtitle: 'غيّر الفترة أو عوامل التصفية لعرض نتائج أخرى.',
          icon: Icons.query_stats_rounded,
        );
      }

      final type = controller.selectedType.value;
      if (type == null) return const SizedBox.shrink();

      final hasTail =
          controller.hasMore ||
          controller.loadMoreError.value != null ||
          controller.isLoadingMore.value;

      final records = RefreshIndicator(
        onRefresh: () => controller.loadReport(refresh: true),
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.pixels >=
                    notification.metrics.maxScrollExtent - 180 &&
                controller.hasMore &&
                !controller.isLoadingMore.value &&
                controller.loadMoreError.value == null) {
              controller.loadReport();
            }
            return false;
          },
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: controller.reports.length + (hasTail ? 1 : 0),
            separatorBuilder: (_, _) => AppSpacing.vSm,
            itemBuilder: (context, index) {
              if (index == controller.reports.length) {
                return CustomCursorLoadMore(
                  hasMore: controller.hasMore,
                  isLoading: controller.isLoadingMore.value,
                  error: controller.loadMoreError.value,
                  onPressed: () => controller.loadReport(),
                  label: 'تحميل المزيد من السجلات',
                );
              }

              return OperationalReportRecordCard(
                record: controller.reports[index],
                type: type,
                currencyCode: controller.reportCurrencyCode,
                columnLabels:
                    controller.selectedReportEntry?.columnLabels ??
                    const <String, String>{},
              );
            },
          ),
        ),
      );

      final refreshFailure = controller.errorMessage.value;
      if (refreshFailure == null) return records;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomErrorState.compact(
            title: 'تعذر تحديث السجلات',
            subtitle: refreshFailure,
            onRetry: () => controller.loadReport(refresh: true),
          ),
          Expanded(child: records),
        ],
      );
    });
  }
}
