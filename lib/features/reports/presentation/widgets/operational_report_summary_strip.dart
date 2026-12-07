import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_summary.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/indicators/custom_interactive_amount_text.dart';

/// شبكة المؤشرات المالية التنفيذية المتجاوبة لملخص التقرير.
class OperationalReportSummaryStrip extends StatelessWidget {
  const OperationalReportSummaryStrip({required this.summary, super.key});

  final OperationalReportSummary summary;

  @override
  Widget build(BuildContext context) {
    final metrics = summary.metrics;
    if (metrics.isEmpty) return const SizedBox.shrink();

    final rawCurrencyCode = summary.values['currency_code'];
    final currencyCode =
        rawCurrencyCode is String &&
            RegExp(r'^[A-Z]{3}$').hasMatch(rawCurrencyCode.trim())
        ? rawCurrencyCode.trim()
        : '';
    final colors = context.colors;
    final palette = <Color>[
      colors.primary,
      colors.secondary,
      colors.success,
      colors.tertiary,
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 720
            ? 4
            : width >= 500
            ? 3
            : 2;
        final totalSpacing = AppSpacing.sm * (columns - 1);
        final itemWidth = (width - totalSpacing) / columns;

        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (var i = 0; i < metrics.length; i++)
              SizedBox(
                width: itemWidth,
                child: _ReportKpiTile(
                  metric: metrics[i],
                  currencyCode: currencyCode,
                  accentColor: palette[i % palette.length],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ReportKpiTile extends StatelessWidget {
  const _ReportKpiTile({
    required this.metric,
    required this.currencyCode,
    required this.accentColor,
  });

  final OperationalReportMetric metric;
  final String currencyCode;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.md),
      borderColor: accentColor.withValues(alpha: 0.24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28.r,
                height: 28.r,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  metric.isCurrency
                      ? Icons.payments_outlined
                      : Icons.insights_rounded,
                  size: 15.r,
                  color: accentColor,
                ),
              ),
              AppSpacing.hXs,
              Expanded(
                child: Text(
                  metric.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.vSm,
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: metric.isCurrency && currencyCode.isEmpty
                ? Text(
                    'غير متاح',
                    maxLines: 1,
                    style: AppTypography.labelLarge.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : metric.isCurrency
                ? CustomInteractiveAmountText(
                    amount: metric.value,
                    currencyCode: currencyCode,
                    trailingText: currencyCode,
                    enableTooltip: true,
                    style: AppTypography.titleMedium.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  )
                : Text(
                    metric.value,
                    maxLines: 1,
                    style: AppTypography.titleMedium.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
