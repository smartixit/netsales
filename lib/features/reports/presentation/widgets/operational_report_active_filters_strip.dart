import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/reports/presentation/controllers/operational_reports_controller.dart';
import 'package:netsales/widgets/badges/custom_chip.dart';

/// شريط يعرض الفلاتر النشطة حالياً في تبويبي الملخص والسجلات مع إمكانية التعديل السريع.
class OperationalReportActiveFiltersStrip extends StatelessWidget {
  const OperationalReportActiveFiltersStrip({
    required this.controller,
    super.key,
  });

  final OperationalReportsController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Obx(() {
      final filters = controller.activeFilterDisplays;
      if (filters.isEmpty) return const SizedBox.shrink();

      return Container(
        margin: EdgeInsets.only(top: AppSpacing.xs),
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.filter_alt_outlined,
              size: 16.r,
              color: colors.primary,
            ),
            AppSpacing.hXs,
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final filter in filters) ...[
                      CustomChip(
                        label: '${filter.label}: ${filter.value}',
                        backgroundColor: colors.primary.withValues(alpha: 0.08),
                        foregroundColor: colors.primary,
                      ),
                      AppSpacing.hXs,
                    ],
                  ],
                ),
              ),
            ),
            TextButton(
              onPressed: () => controller.selectReportPane(0),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              ),
              child: Text(
                'تعديل',
                style: AppTypography.labelSmall.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: controller.clearFilters,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              ),
              child: Text(
                'مسح',
                style: AppTypography.labelSmall.copyWith(
                  color: colors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
