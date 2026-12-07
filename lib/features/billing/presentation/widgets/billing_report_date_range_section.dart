import 'package:document_engine/document_engine.dart';
import 'package:flutter/material.dart';
import 'package:netsales/features/billing/presentation/actions/billing_report_date_range_action.dart';
import 'package:netsales/features/billing/presentation/formatters/billing_report_date_range_formatter.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';

class BillingReportDateRangeSection extends StatelessWidget {
  const BillingReportDateRangeSection({
    required this.criteria,
    required this.hasFromDate,
    required this.hasToDate,
    required this.onChanged,
    this.english = false,
    super.key,
  });

  final ReportCriteria criteria;
  final bool hasFromDate;
  final bool hasToDate;
  final ValueChanged<ReportCriteria> onChanged;
  final bool english;

  @override
  Widget build(BuildContext context) {
    if (!hasFromDate && !hasToDate) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (hasFromDate)
          CustomButton.outline(
            text: BillingReportDateRangeFormatter.label(
              title: english ? 'From date' : 'من تاريخ',
              value: criteria.filters['from_date'],
            ),
            prefix: Icons.calendar_today,
            onPressed: () => BillingReportDateRangeAction.pickDate(
              context: context,
              criteria: criteria,
              filterKey: 'from_date',
              english: english,
              onChanged: onChanged,
            ),
          ),
        if (hasToDate)
          CustomButton.outline(
            text: BillingReportDateRangeFormatter.label(
              title: english ? 'To date' : 'إلى تاريخ',
              value: criteria.filters['to_date'],
            ),
            prefix: Icons.event,
            onPressed: () => BillingReportDateRangeAction.pickDate(
              context: context,
              criteria: criteria,
              filterKey: 'to_date',
              english: english,
              onChanged: onChanged,
            ),
          ),
        CustomButton.text(
          text: english ? 'Clear filters' : 'مسح الفلاتر',
          onPressed: () => onChanged(ReportCriteria()),
        ),
      ],
    );
  }
}
