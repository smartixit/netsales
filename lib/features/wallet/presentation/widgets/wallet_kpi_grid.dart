import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

/// عنصر مؤشر مالي واحد داخل شبكة المؤشرات بأسلوب قيد.
class WalletKpiItem {
  const WalletKpiItem({
    required this.label,
    required this.icon,
    required this.accentColor,
    this.amount,
    this.currency,
    this.valueText,
  });

  final String label;
  final IconData icon;
  final Color accentColor;
  final double? amount;
  final String? currency;
  final String? valueText;
}

/// شبكة مؤشرات حيوية تفاعلية لملخص حركات المحفظة بأسلوب `DetailKpiGrid` في قيد.
class WalletKpiGrid extends StatelessWidget {
  const WalletKpiGrid({super.key, required this.items});

  final List<WalletKpiItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 4 : 2;
        final totalSpacing = AppSpacing.sm * (columns - 1);
        final itemWidth = (constraints.maxWidth - totalSpacing) / columns;

        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: items
              .map(
                (item) => SizedBox(
                  width: itemWidth,
                  child: _WalletKpiTile(item: item),
                ),
              )
              .toList(growable: false),
        );
      },
    );
  }
}

class _WalletKpiTile extends StatelessWidget {
  const _WalletKpiTile({required this.item});

  final WalletKpiItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final displayValue = item.valueText ??
        AmountFormatter.format((item.amount ?? 0).toStringAsFixed(2));

    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.md),
      borderColor: item.accentColor.withValues(alpha: 0.22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30.r,
                height: 30.r,
                decoration: BoxDecoration(
                  color: item.accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(item.icon, size: 16.r, color: item.accentColor),
              ),
              AppSpacing.hXs,
              Expanded(
                child: Text(
                  item.label,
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    displayValue,
                    maxLines: 1,
                    style: AppTypography.titleMedium.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              if (item.currency != null && item.valueText == null) ...[
                const SizedBox(width: 4),
                Text(
                  item.currency!,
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
