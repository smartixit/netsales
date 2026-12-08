import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

/// عمود عرض في جدول السجلات.
class CustomLedgerColumn {
  const CustomLedgerColumn({
    required this.label,
    required this.width,
    this.alignment = TextAlign.start,
    this.labelColor,
  });

  final String label;
  final double width;
  final TextAlign alignment;
  final Color? labelColor;
}

/// خلية نصية مستقلة عن أي كيان أو نموذج خاص بوحدة معينة.
class CustomLedgerCell {
  const CustomLedgerCell({
    required this.text,
    this.child,
    this.color,
    this.fontWeight = FontWeight.w400,
  });

  final String text;
  final Widget? child;
  final Color? color;
  final FontWeight fontWeight;
}

/// صف عام داخل جدول السجلات.
class CustomLedgerRow {
  const CustomLedgerRow({required this.cells, this.onTap});

  final List<CustomLedgerCell> cells;
  final VoidCallback? onTap;
}

/// مجموعة صفوف اختيارية بعنوان، مثل تجميع الحركات حسب اليوم.
class CustomLedgerGroup {
  const CustomLedgerGroup({required this.label, required this.rows});

  final String label;
  final List<CustomLedgerRow> rows;
}

/// جدول سجلات عام. يستقبل بيانات عرض جاهزة ولا يعتمد على كيانات الوحدات.
class CustomLedgerTable extends StatelessWidget {
  const CustomLedgerTable({
    super.key,
    required this.columns,
    required this.groups,
  });

  final List<CustomLedgerColumn> columns;
  final List<CustomLedgerGroup> groups;

  double get _tableWidth =>
      columns.fold<double>(0, (total, column) => total + column.width) +
      (AppSpacing.sm * 2);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return CustomSurfaceCard(
      padding: EdgeInsets.zero,
      borderColor: colors.outlineVariant.withValues(alpha: 0.55),
      child: ClipRRect(
        borderRadius: AppRadius.lgRadius,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: _tableWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  constraints: BoxConstraints(minHeight: 38.h),
                  color: colors.surfaceContainerHigh,
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  child: Row(
                    children: [
                      for (final column in columns)
                        SizedBox(
                          width: column.width,
                          child: Text(
                            column.label,
                            textAlign: column.alignment,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelMedium.copyWith(
                              color:
                                  column.labelColor ?? colors.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                for (final group in groups) ...[
                  Container(
                    constraints: BoxConstraints(minHeight: 32.h),
                    color: colors.surfaceContainerLow,
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 13.r,
                          color: colors.primary,
                        ),
                        AppSpacing.hXs,
                        Flexible(
                          child: Text(
                            group.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSmall.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        AppSpacing.hXs,
                        Text(
                          '(${group.rows.length})',
                          style: AppTypography.labelSmall.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (
                    var rowIndex = 0;
                    rowIndex < group.rows.length;
                    rowIndex++
                  )
                    _CustomLedgerDataRow(
                      columns: columns,
                      row: group.rows[rowIndex],
                      isEven: rowIndex.isOdd,
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomLedgerDataRow extends StatelessWidget {
  const _CustomLedgerDataRow({
    required this.columns,
    required this.row,
    required this.isEven,
  });

  final List<CustomLedgerColumn> columns;
  final CustomLedgerRow row;
  final bool isEven;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: row.onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: 52.h),
        color: isEven ? colors.surfaceContainerLowest : colors.surface,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            for (var index = 0; index < columns.length; index++)
              SizedBox(
                width: columns[index].width,
                child:
                    index < row.cells.length && row.cells[index].child != null
                    ? row.cells[index].child!
                    : Text(
                        index < row.cells.length ? row.cells[index].text : '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: columns[index].alignment,
                        style: AppTypography.bodySmall.copyWith(
                          color: index < row.cells.length
                              ? row.cells[index].color ?? colors.onSurface
                              : colors.onSurface,
                          fontWeight: index < row.cells.length
                              ? row.cells[index].fontWeight
                              : FontWeight.w400,
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
