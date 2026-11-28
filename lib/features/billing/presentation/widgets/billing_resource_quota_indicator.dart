import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';

class BillingResourceQuotaIndicator extends StatelessWidget {
  const BillingResourceQuotaIndicator({
    required this.quota,
    super.key,
  });

  final Map<String, dynamic> quota;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final used = (quota['used'] as num?)?.toInt() ?? 0;
    final limit = (quota['limit'] as num?)?.toInt();
    final remaining = (quota['remaining'] as num?)?.toInt();
    final percentage = (quota['utilization_percent'] as num?)?.toDouble();
    final unlimited = quota['unlimited'] == true;
    final exhausted = quota['exhausted'] == true;
    final progress = (percentage ?? 0).clamp(0.0, 100.0) / 100;
    final progressColor = exhausted ? colors.error : colors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('الاستهلاك الفعلي', style: AppTypography.labelMedium),
        AppSpacing.vXs,
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            Text('المستخدم: $used', style: AppTypography.bodySmall),
            Text(
              unlimited ? 'الحد الأقصى: غير محدود' : 'الحد الأقصى: ${limit ?? '—'}',
              style: AppTypography.bodySmall,
            ),
            Text(
              unlimited ? 'المتبقي: غير محدود' : 'المتبقي: ${remaining ?? '—'}',
              style: AppTypography.bodySmall.copyWith(
                color: exhausted ? colors.error : colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Text(
          exhausted ? 'الحصة مستنفدة' : 'الحصة غير مستنفدة',
          style: AppTypography.labelSmall.copyWith(
            color: exhausted ? colors.error : colors.success,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (!unlimited) ...[
          AppSpacing.vXs,
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                children: [
                  Container(
                    height: 6.h,
                    width: constraints.maxWidth,
                    color: colors.surfaceContainerHighest,
                  ),
                  Container(
                    height: 6.h,
                    width: constraints.maxWidth * progress,
                    decoration: BoxDecoration(
                      color: progressColor,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AppSpacing.vXxs,
          Text(
            '${percentage?.toStringAsFixed(1) ?? '0.0'}% من الحصة مستخدم',
            style: AppTypography.caption.copyWith(
              color: exhausted ? colors.error : colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
