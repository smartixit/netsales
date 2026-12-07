import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_report_chart.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_report_summary_entry.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class BillingReportSummarySection extends StatelessWidget {
  const BillingReportSummarySection({
    required this.summary,
    required this.charts,
    required this.arabicLabel,
    this.title = 'ملخص التقرير',
    super.key,
  });

  final Map<String, dynamic> summary;
  final List<Map<String, dynamic>> charts;
  final String Function(String key) arabicLabel;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomSurfaceCard(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.titleSmall),
              AppSpacing.vSm,
              for (final entry in summary.entries)
                BillingReportSummaryEntry(
                  entry: entry,
                  resolveLabel: arabicLabel,
                ),
            ],
          ),
        ),
        for (final chart in charts)
          BillingReportChart(payload: chart),
      ],
    );
  }
}
