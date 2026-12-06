import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_record.dart';
import 'package:netsales/widgets/cards/custom_detail_info_section.dart';

/// نافذة تفاصيل السجل التشغيلي عند النقر على أي بطاقة سجل.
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
    builder: (_) =>
        OperationalReportRecordDetailSheet(
          record: record,
          title: title,
          columnLabels: columnLabels,
        ),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final entries = record.values.entries
        .where(
          (entry) =>
              entry.value != null &&
              entry.value.toString().trim().isNotEmpty &&
              entry.value is! Map &&
              entry.value is! List,
        )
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
              child: CustomDetailInfoSection(
                title: 'حقول السجل من الخادم',
                icon: Icons.dataset_outlined,
                children: [
                  for (var i = 0; i < entries.length; i++) ...[
                    if (i > 0) const CustomDetailInfoDivider(),
                    CustomDetailInfoTile(
                      icon: Icons.label_outline_rounded,
                      label: columnLabels[entries[i].key] ?? entries[i].key,
                      value: entries[i].value.toString(),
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
