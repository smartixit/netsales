import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/reports/operational_report_chart_label_mapper.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_catalog.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_summary.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';
import 'package:netsales/widgets/charts/charting.dart';

/// Responsive chart cards for server-provided operational report aggregates.
class OperationalReportChartsSection extends StatelessWidget {
  const OperationalReportChartsSection({
    required this.summary,
    required this.type,
    super.key,
  });

  final OperationalReportSummary summary;
  final OperationalReportType type;

  @override
  Widget build(BuildContext context) {
    final chartValues = summary.charts;
    final rawCurrency = summary.values['currency_code'];
    final currencyCode =
        rawCurrency is String &&
            RegExp(r'^[A-Z]{3}$').hasMatch(rawCurrency.trim())
        ? rawCurrency.trim()
        : '';
    final slots = summary.chartSlots
        .where(
          (slot) =>
              chartValues[slot.id]?.isNotEmpty == true &&
              (slot.valueKey != 'amount' || currencyCode.isNotEmpty),
        )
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
                  reportType: type,
                  currencyCode: currencyCode,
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
    required this.reportType,
    required this.currencyCode,
  });

  final OperationalReportChartSlot slot;
  final List<Map<String, dynamic>> rawPoints;
  final OperationalReportType reportType;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final points = rawPoints
        .map((point) {
          final rawValue = point[slot.valueKey];
          final value = rawValue is num
              ? rawValue
              : num.tryParse(rawValue?.toString() ?? '');
          final rawLabel = point[slot.labelKey]?.toString() ?? '—';
          return ChartDataPoint(
            x: OperationalReportChartLabelMapper.resolve(
              reportType: reportType.wireValue,
              rawValue: rawLabel,
            ),
            y: value,
          );
        })
        .where((point) => point.y?.isFinite == true)
        .toList(growable: false);

    final chartType = slot.chartType == 'line' ? ChartType.line : ChartType.bar;
    final chartTitle = slot.valueKey == 'amount'
        ? '${slot.label} ($currencyCode)'
        : slot.label;
    final series = ChartSeries(
      id: slot.id,
      name: chartTitle,
      type: chartType,
      data: points,
    );
    final definition = ChartDefinition(
      family: ChartFamily.cartesian,
      type: chartType,
      series: [series],
      options: ChartOptions(
        showMarkers: chartType == ChartType.line,
        showTooltip: true,
        showLegend: false,
        animate: true,
      ),
    );

    return ChartCard(
      title: chartTitle,
      height: 250,
      chart: ChartRenderer(definition: definition),
      series: [series],
    );
  }
}
