import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_catalog.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_summary.dart';
import 'package:netsales/widgets/charts/charting.dart';

/// قسم الرسوم البيانية التحليلية المتجاوب للتقارير التشغيلية.
class OperationalReportChartsSection extends StatelessWidget {
  const OperationalReportChartsSection({required this.summary, super.key});

  final OperationalReportSummary summary;

  @override
  Widget build(BuildContext context) {
    final chartValues = summary.charts;
    final slots = summary.chartSlots
        .where((slot) => chartValues[slot.id]?.isNotEmpty == true)
        .toList(growable: false);
    if (slots.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 440.0;
        final isTwoColumn = width >= 700 && slots.length > 1;
        final cardWidth = isTwoColumn ? (width - AppSpacing.md) / 2 : width;

        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final slot in slots)
              SizedBox(
                width: cardWidth,
                child: _ReportChartCard(
                  slot: slot,
                  rawPoints: chartValues[slot.id]!,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ReportChartCard extends StatelessWidget {
  const _ReportChartCard({
    required this.slot,
    required this.rawPoints,
  });

  final OperationalReportChartSlot slot;
  final List<Map<String, dynamic>> rawPoints;

  @override
  Widget build(BuildContext context) {
    final points = rawPoints
        .map((point) {
          final rawValue = point[slot.valueKey];
          final value = rawValue is num
              ? rawValue
              : num.tryParse(rawValue?.toString() ?? '');
          return ChartDataPoint(
            x: point[slot.labelKey]?.toString() ?? '—',
            y: value,
          );
        })
        .where((point) => point.y != null)
        .toList(growable: false);

    final type = slot.chartType == 'line' ? ChartType.line : ChartType.bar;
    final series = ChartSeries(
      id: slot.id,
      name: slot.label,
      type: type,
      data: points,
    );
    final definition = ChartDefinition(
      family: ChartFamily.cartesian,
      type: type,
      series: [series],
      options: ChartOptions(
        showMarkers: type == ChartType.line,
        showTooltip: true,
        showLegend: false,
        animate: true,
      ),
    );

    return ChartCard(
      title: slot.label,
      height: 250,
      chart: ChartRenderer(definition: definition),
      series: [series],
    );
  }
}
