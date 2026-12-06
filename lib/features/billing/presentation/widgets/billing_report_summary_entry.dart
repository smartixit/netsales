import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/formatters/billing_report_summary_value_formatter.dart';

class BillingReportSummaryEntry extends StatelessWidget {
  const BillingReportSummaryEntry({
    required this.entry,
    required this.resolveLabel,
    super.key,
  });

  final MapEntry<String, dynamic> entry;
  final String Function(String key) resolveLabel;

  @override
  Widget build(BuildContext context) {
    final value = entry.value;

    if (value is Map<String, dynamic>) {
      return Padding(
        padding: EdgeInsets.only(top: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              resolveLabel(entry.key),
              style: AppTypography.titleSmall,
            ),
            AppSpacing.vXs,
            for (final nested in value.entries)
              BillingReportSummaryValueRow(
                label: resolveLabel(nested.key),
                keyName: nested.key,
                value: nested.value,
              ),
          ],
        ),
      );
    }

    if (value is List<dynamic>) {
      final records = value.whereType<Map<String, dynamic>>().toList(
        growable: false,
      );

      return Padding(
        padding: EdgeInsets.only(top: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              resolveLabel(entry.key),
              style: AppTypography.titleSmall,
            ),
            AppSpacing.vXs,
            for (final record in records)
              BillingReportSummaryFieldsRow(
                record: record,
                resolveLabel: resolveLabel,
              ),
          ],
        ),
      );
    }

    return BillingReportSummaryValueRow(
      label: resolveLabel(entry.key),
      keyName: entry.key,
      value: value,
    );
  }
}

class BillingReportSummaryValueRow extends StatelessWidget {
  const BillingReportSummaryValueRow({
    required this.label,
    required this.keyName,
    required this.value,
    super.key,
  });

  final String label;
  final String keyName;
  final Object? value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Text(
        '$label: \${BillingReportSummaryValueFormatter.format(keyName, value)}',
        style: AppTypography.bodySmall,
      ),
    );
  }
}

class BillingReportSummaryFieldsRow extends StatelessWidget {
  const BillingReportSummaryFieldsRow({
    required this.record,
    required this.resolveLabel,
    super.key,
  });

  final Map<String, dynamic> record;
  final String Function(String key) resolveLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final field in record.entries)
            BillingReportSummaryValueRow(
              label: resolveLabel(field.key),
              keyName: field.key,
              value: field.value,
            ),
        ],
      ),
    );
  }
}
