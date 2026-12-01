import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_entity.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

/// مؤشر التسهيل الائتماني والقدرة الشرائية المرئي بأسلوب قيد التنفيذي.
class PosWalletPurchasingPowerGauge extends StatelessWidget {
  const PosWalletPurchasingPowerGauge({super.key, required this.wallet});

  final PosWalletEntity wallet;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasFacility = wallet.hasCreditFacility;
    final creditLimit = wallet.creditLimit ?? 0;
    final availableOverdraft = wallet.availableOverdraftCapacity;

    final double availableRatio = hasFacility && creditLimit > 0
        ? (availableOverdraft / creditLimit).clamp(0.0, 1.0)
        : 0.0;

    final creditLimitFormatted = hasFacility
        ? AmountFormatter.format(creditLimit.toStringAsFixed(2))
        : 'غير معتمد';
    final availableFormatted = hasFacility
        ? AmountFormatter.format(availableOverdraft.toStringAsFixed(2))
        : '—';
    final purchasingPowerFormatted = AmountFormatter.format(
      wallet.totalPurchasingPower.toStringAsFixed(2),
    );

    final Color barColor = availableRatio > 0.5
        ? colors.success
        : availableRatio > 0.2
        ? colors.warning
        : colors.error;

    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34.r,
                height: 34.r,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  Icons.speed_rounded,
                  size: 18.r,
                  color: colors.primary,
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'التسهيل والقدرة الشرائية',
                      style: AppTypography.titleSmall.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'قيم معتمدة من النظام المالي',
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasFacility)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: barColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(
                    'متاح ${(availableRatio * 100).toStringAsFixed(0)}%',
                    style: AppTypography.labelSmall.copyWith(
                      color: barColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          if (hasFacility) ...[
            AppSpacing.vMd,
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Container(
                height: 8.h,
                width: double.infinity,
                color: colors.surfaceContainerHighest,
                child: FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: availableRatio,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
              ),
            ),
          ],
          AppSpacing.vMd,
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 400;
              final columns = isCompact ? 2 : 3;
              final totalSpacing = AppSpacing.sm * (columns - 1);
              final itemWidth = (constraints.maxWidth - totalSpacing) / columns;

              return Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: _WalletMetricTile(
                      label: 'السقف الائتماني',
                      value: creditLimitFormatted,
                      currency: hasFacility ? wallet.currencyCode : null,
                      valueColor: colors.onSurface,
                      icon: Icons.shield_outlined,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _WalletMetricTile(
                      label: 'المتاح من التسهيل',
                      value: availableFormatted,
                      currency: hasFacility ? wallet.currencyCode : null,
                      valueColor: colors.primary,
                      icon: Icons.account_balance_wallet_outlined,
                    ),
                  ),
                  SizedBox(
                    width: isCompact ? constraints.maxWidth : itemWidth,
                    child: _WalletMetricTile(
                      label: 'القدرة الشرائية الإجمالية',
                      value: purchasingPowerFormatted,
                      currency: wallet.currencyCode,
                      valueColor: colors.success,
                      icon: Icons.bolt_rounded,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _WalletMetricTile extends StatelessWidget {
  const _WalletMetricTile({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.icon,
    this.currency,
  });

  final String label;
  final String value;
  final String? currency;
  final Color valueColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13.r, color: valueColor),
              AppSpacing.hXxs,
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.vXs,
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: AppTypography.titleSmall.copyWith(
                      color: valueColor,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                ),
              ),
              if (currency != null) ...[
                const SizedBox(width: 4),
                Text(
                  currency!,
                  style: AppTypography.labelSmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
