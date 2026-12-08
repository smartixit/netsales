import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_record.dart';
import 'package:netsales/widgets/cards/custom_detail_info_section.dart';

/// Presents report record data using the report catalog's user-facing labels.
class OperationalReportRecordDetailSheet extends StatelessWidget {
  const OperationalReportRecordDetailSheet({
    required this.record,
    required this.title,
    required this.columnLabels,
    super.key,
  });

  final OperationalReportRecord record;
  final String title;
  final Map<String, String> columnLabels;

  static Future<void> show(
    BuildContext context, {
    required OperationalReportRecord record,
    required String title,
    required Map<String, String> columnLabels,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => OperationalReportRecordDetailSheet(
      record: record,
      title: title,
      columnLabels: columnLabels,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final entries = columnLabels.entries
        .where((column) {
          final value = record.values[column.key];
          return column.value.trim().isNotEmpty &&
              value != null &&
              value.toString().trim().isNotEmpty &&
              value is! Map &&
              value is! List;
        })
        .toList(growable: false);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.78,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: colors.outlineVariant,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          ),
          AppSpacing.vMd,
          Text(
            title,
            style: AppTypography.titleMedium.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          AppSpacing.vMd,
          Flexible(
            child: SingleChildScrollView(
              child: entries.isEmpty
                  ? Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                      child: Text(
                        'لا توجد تفاصيل إضافية متاحة لهذا السجل.',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMedium.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    )
                  : CustomDetailInfoSection(
                      title: 'تفاصيل السجل',
                      icon: Icons.receipt_long_outlined,
                      children: [
                        for (var i = 0; i < entries.length; i++) ...[
                          if (i > 0) const CustomDetailInfoDivider(),
                          CustomDetailInfoTile(
                            icon: Icons.info_outline_rounded,
                            label: entries[i].value,
                            value: record.values[entries[i].key].toString(),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
