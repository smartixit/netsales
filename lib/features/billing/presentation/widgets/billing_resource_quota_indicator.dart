import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/entities/billing_resource_quota_entity.dart';

class BillingResourceQuotaIndicator extends StatelessWidget {
  const BillingResourceQuotaIndicator({
    required this.quota,
    super.key,
  });

  final BillingResourceQuotaEntity quota;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final used = quota.used;
    final limit = quota.limit;
    final remaining = quota.remaining;
    final percentage = quota.utilizationPercent;
    final unlimited = quota.unlimited;
    final exhausted = quota.exhausted;
    final progress = (percentage ?? 0).clamp(0.0, 100.0) / 100;
    final progressColor = exhausted ? colors.error : colors.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'الاستهلاك الفعلي',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.labelMedium,
        ),
        AppSpacing.vXxs,
        Text(
          unlimited ? '$used مستخدم' : '$used / ${limit ?? '—'}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.titleSmall,
        ),
        AppSpacing.vXxs,
        Text(
          unlimited ? 'غير محدود' : 'المتبقي: ${remaining ?? '—'}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodySmall.copyWith(
            color: exhausted ? colors.error : colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        AppSpacing.vXxs,
        Text(
          exhausted ? 'الحصة مستنفدة' : 'الحصة غير مستنفدة',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.labelSmall.copyWith(
            color: exhausted ? colors.error : colors.success,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (!unlimited) ...[
          AppSpacing.vXs,
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6.h,
              backgroundColor: colors.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
          AppSpacing.vXxs,
          Text(
            '${percentage?.toStringAsFixed(1) ?? '0.0'}% من الحصة مستخدم',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              color: exhausted ? colors.error : colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
