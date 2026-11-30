import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/widgets/cards/models/executive_card_item_data.dart';
import 'package:netsales/widgets/pickers/custom_color_picker.dart';

/// Optional expandable content section. The caller owns expansion state.
class ExecutiveCardItemsAccordion extends StatelessWidget {
  const ExecutiveCardItemsAccordion({
    super.key,
    required this.items,
    required this.title,
    required this.isExpanded,
    this.onToggle,
    this.previewLabels = const [],
    this.expandLabel = 'عرض البنود',
    this.collapseLabel = 'إخفاء البنود',
  });

  final List<ExecutiveCardItemData> items;
  final String title;
  final bool isExpanded;
  final VoidCallback? onToggle;
  final List<String> previewLabels;
  final String expandLabel;
  final String collapseLabel;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final colors = context.colors;
    final interactive = onToggle != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.fastOutSlowIn,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow.withValues(alpha: .5),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isExpanded
              ? colors.primary.withValues(alpha: .35)
              : colors.outlineVariant.withValues(alpha: .5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16.r),
            child: InkWell(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(16.r),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.r, vertical: 10.r),
                child: Row(
                  children: [
                    for (var i = 0; i < items.take(4).length; i++) ...[
                      if (i > 0) AppSpacing.hXxs,
                      Container(
                        width: 5.r,
                        height: 30.r,
                        decoration: BoxDecoration(
                          color: CustomColorPicker.parseHex(
                            items[i].colorHex,
                            fallback: colors.primary,
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                      ),
                    ],
                    AppSpacing.hSm,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: AppTypography.labelLarge.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (previewLabels.isNotEmpty && !isExpanded) ...[
                            AppSpacing.vXxs,
                            Text(
                              previewLabels.join(' • '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.copyWith(
                                color: colors.primary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (interactive) ...[
                      Text(
                        isExpanded ? collapseLabel : expandLabel,
                        style: AppTypography.caption.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      AppSpacing.hXxs,
                      AnimatedRotation(
                        turns: isExpanded ? .5 : 0,
                        duration: const Duration(milliseconds: 280),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: colors.primary,
                          size: 20.r,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          ClipRect(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.fastOutSlowIn,
              alignment: Alignment.topCenter,
              child: isExpanded
                  ? Padding(
                      padding: EdgeInsets.fromLTRB(10.r, 0, 10.r, 10.r),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Divider(
                            color: colors.outlineVariant.withValues(alpha: .25),
                            height: 1,
                          ),
                          for (final item in items) ...[
                            AppSpacing.vSm,
                            _ExecutiveItemRow(item: item),
                          ],
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExecutiveItemRow extends StatelessWidget {
  const _ExecutiveItemRow({required this.item});

  final ExecutiveCardItemData item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4.r,
          height: 28.r,
          decoration: BoxDecoration(
            color: CustomColorPicker.parseHex(
              item.colorHex,
              fallback: colors.primary,
            ),
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
        ),
        AppSpacing.hSm,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMedium.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (item.subtitle != null) ...[
                AppSpacing.vXxs,
                Text(
                  item.subtitle!,
                  style: AppTypography.caption.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        AppSpacing.hSm,
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                AmountFormatter.formatValue(item.totalAmount),
                style: AppTypography.labelLarge.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            if (item.discountAmount > 0)
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  'خصم: ${AmountFormatter.formatValue(item.discountAmount)}',
                  style: AppTypography.labelSmall.copyWith(
                    color: colors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
