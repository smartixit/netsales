import 'package:document_engine/document_engine.dart';
import 'package:flutter/material.dart';
import 'package:netsales/widgets/pickers/custom_date_picker_modal.dart';

class BillingReportDateRangeAction {
  const BillingReportDateRangeAction._();

  static Future<void> pickDate({
    required BuildContext context,
    required ReportCriteria criteria,
    required String filterKey,
    required bool english,
    required ValueChanged<ReportCriteria> onChanged,
  }) async {
    final current = criteria.filters[filterKey];
    final initial = current is ReportDateFilterValue
        ? current.value
        : DateTime.now();
    final selected = await CustomDatePickerModal.showDialog(
      context: context,
      initialValue: [initial],
      title: english
          ? (filterKey == 'from_date' ? 'Select start date' : 'Select end date')
          : (filterKey == 'from_date' ? 'اختر تاريخ البداية' : 'اختر تاريخ النهاية'),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    final value = selected != null && selected.isNotEmpty
        ? selected.first
        : null;
    if (value == null) return;

    if (filterKey == 'from_date') {
      final end = criteria.filters['to_date'];
      if (end is ReportDateFilterValue && value.isAfter(end.value)) return;
    } else {
      final start = criteria.filters['from_date'];
      if (start is ReportDateFilterValue && value.isBefore(start.value)) {
        return;
      }
    }

    final next = Map<String, ReportFilterValue>.from(criteria.filters)
      ..[filterKey] = ReportDateFilterValue(value);
    onChanged(ReportCriteria(filters: next));
  }
}
