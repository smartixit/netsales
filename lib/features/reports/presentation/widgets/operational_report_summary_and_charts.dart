import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/features/reports/presentation/controllers/operational_reports_controller.dart';
import 'package:netsales/features/reports/presentation/widgets/operational_report_charts_section.dart';
import 'package:netsales/features/reports/presentation/widgets/operational_report_summary_strip.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';

/// Presents report metrics and charts with independent loading and error states.
class OperationalReportSummaryAndCharts extends StatelessWidget {
  const OperationalReportSummaryAndCharts({
    required this.controller,
    super.key,
  });

  final OperationalReportsController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final summary = controller.summary.value;
      if (summary == null) {
        final failure =
            controller.summaryError.value ?? controller.errorMessage.value;
        if (controller.isLoading.value) {
          return const CustomStateView.loading(
            presentation: CustomStatePresentation.skeletonOnly,
            skeleton: CustomStateSkeleton(
              layout: CustomStateSkeletonLayout.grid,
              itemCount: 4,
              cardHeight: 92,
              maxColumns: 2,
            ),
          );
        }
        if (failure != null) {
          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: CustomErrorState.compact(
              title: 'تعذر تحميل ملخص التقرير',
              subtitle: failure,
              onRetry: () => controller.loadReport(refresh: true),
            ),
          );
        }
        return const SizedBox.shrink();
      }

      final includeMetrics = controller.presentation.value.includeMetrics;
      final includeCharts = controller.presentation.value.includeCharts;
      final rawCurrency = summary.values['currency_code'];
      final metricsRequireCurrency = includeMetrics &&
          summary.metrics.any((metric) => metric.isCurrency);
      final chartsRequireCurrency = includeCharts &&
          summary.chartSlots.any((slot) => slot.valueKey == 'amount');
      final requiresCurrency = metricsRequireCurrency || chartsRequireCurrency;
      final currencyIsValid = rawCurrency is String &&
          RegExp(r'^[A-Z]{3}$').hasMatch(rawCurrency.trim());

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (requiresCurrency && !currencyIsValid)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: CustomErrorState.compact(
                title: 'عملة البيانات المالية غير متاحة',
                subtitle:
                    'لم يرسل الخادم رمز عملة صالحاً؛ لن تُعرض القيم المالية دون عملتها.',
              ),
            ),
          if (includeMetrics)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: OperationalReportSummaryStrip(summary: summary),
            ),
          if (includeCharts)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: OperationalReportChartsSection(
                summary: summary,
                type: controller.selectedType.value!,
              ),
            ),
        ],
      );
    });
  }
}
