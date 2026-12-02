import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';
import 'package:netsales/features/reports/presentation/controllers/operational_reports_controller.dart';
import 'package:netsales/widgets/interactions/custom_interactive_bounce.dart';

/// شريط اختيار نوع التقرير التشغيلي بأسلوب البطاقات التنفيذية الفاخرة.
class OperationalReportTypeSelector extends StatelessWidget {
  const OperationalReportTypeSelector({
    required this.controller,
    required this.types,
    super.key,
  });

  final OperationalReportsController controller;
  final List<OperationalReportType> types;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50.h,
      child: Obx(
        () => ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: types.length,
          separatorBuilder: (_, _) => AppSpacing.hXs,
          itemBuilder: (context, index) {
            final type = types[index];
            final selected = controller.selectedType.value == type;
            return _ReportTypePill(
              label: controller.reportLabel(type),
              icon: _iconForType(type),
              selected: selected,
              onTap: () => controller.selectType(type),
            );
          },
        ),
      ),
    );
  }

  IconData _iconForType(OperationalReportType type) => switch (type) {
    OperationalReportType.sales => Icons.point_of_sale_rounded,
    OperationalReportType.expenses => Icons.receipt_long_rounded,
    OperationalReportType.networkWallet => Icons.account_balance_rounded,
    OperationalReportType.posWallet => Icons.account_balance_wallet_rounded,
    OperationalReportType.debtAging => Icons.schedule_rounded,
    OperationalReportType.requests => Icons.inventory_2_rounded,
    _ => Icons.analytics_rounded,
  };
}

class _ReportTypePill extends StatelessWidget {
  const _ReportTypePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return CustomInteractiveBounce(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.primary,
                    colors.primary.withValues(alpha: 0.88),
                  ],
                )
              : null,
          color: selected ? null : colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected
                ? colors.primary
                : colors.outlineVariant.withValues(alpha: 0.5),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.22),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 17.r,
              color: selected ? colors.onPrimary : colors.primary,
            ),
            AppSpacing.hXs,
            Text(
              label,
              style: AppTypography.labelLarge.copyWith(
                color: selected ? colors.onPrimary : colors.onSurface,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
