import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_elevation.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/interactions/custom_interactive_bounce.dart';

// ─────────────────────────────────────────────────────────────────────────────
// نموذج بيانات عنصر القطاع (SegmentItem)
// ─────────────────────────────────────────────────────────────────────────────
/// يمثل تعريف قطاع واحد داخل [CustomSegmentedBar].
///
/// - [label]         : نص عنوان التبويب.
/// - [count]         : عدد العناصر الحية (يظهر كشارة). اتركه صفراً لإخفاء الشارة.
/// - [highlightBadge]: إن true، تُلوَّن الشارة بلون التحذير (warning) للفت الانتباه.
/// - [icon]          : أيقونة اختيارية تُعرض قبل النص.
class CustomSegmentItem {
  final String label;
  final int count;
  final bool highlightBadge;
  final IconData? icon;

  const CustomSegmentItem({
    required this.label,
    this.count = 0,
    this.highlightBadge = false,
    this.icon,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// الودجت الرئيسي (CustomSegmentedBar)
// ─────────────────────────────────────────────────────────────────────────────
/// شريط تبويب قطاعي قابل لإعادة الاستخدام بالكامل (Generic Segmented Tab Bar).
///
/// الوضع الافتراضي يحافظ على توزيع القطاعات بالتساوي. عند تفعيل [scrollable]
/// تتحول القطاعات إلى عرض أفقي قابل للتمرير، بعرض طبيعي مضبوط بحد أدنى وأقصى؛
/// ويظهر التمرير فقط عندما يتجاوز المحتوى المساحة المتاحة.
///
/// لا يحمل المكون أي حالة داخلية أو مرجعاً إلى Feature أو Controller محدد.
class CustomSegmentedBar extends StatelessWidget {
  /// الفهرس النشط حالياً.
  final int selectedIndex;

  /// استدعاء عند النقر على قطاع جديد — يمرر فهرسه.
  final ValueChanged<int> onSegmentChanged;

  /// قائمة القطاعات المطلوب عرضها.
  final List<CustomSegmentItem> items;

  /// Padding خارجي للحاوية — القيمة الافتراضية تتبع [AppSpacing].
  final EdgeInsetsGeometry? padding;

  /// Uses tighter horizontal insets while preserving a 44 logical-pixel touch target.
  final bool compact;

  /// Enables a single horizontal row that scrolls only when its contents overflow.
  final bool scrollable;

  /// Minimum width of each segment while [scrollable] is enabled.
  final double minSegmentWidth;

  /// Maximum width reserved for a segment label while [scrollable] is enabled.
  final double maxSegmentWidth;

  const CustomSegmentedBar({
    super.key,
    required this.selectedIndex,
    required this.onSegmentChanged,
    required this.items,
    this.padding,
    this.compact = false,
    this.scrollable = false,
    this.minSegmentWidth = 112,
    this.maxSegmentWidth = 184,
  }) : assert(
         items.length >= 2,
         'CustomSegmentedBar requires at least 2 items',
       ),
       assert(minSegmentWidth > 0),
       assert(maxSegmentWidth > 0);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: padding ?? EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: scrollable
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < items.length; i++) ...[
                    if (i > 0) AppSpacing.hXs,
                    ConstrainedBox(
                      constraints: BoxConstraints(minWidth: minSegmentWidth),
                      child: _SegmentTab(
                        item: items[i],
                        isSelected: selectedIndex == i,
                        onTap: () => onSegmentChanged(i),
                        compact: compact,
                        scrollable: true,
                        maxSegmentWidth: maxSegmentWidth,
                      ),
                    ),
                  ],
                ],
              ),
            )
          : Row(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  if (i > 0) AppSpacing.hXs,
                  Expanded(
                    child: _SegmentTab(
                      item: items[i],
                      isSelected: selectedIndex == i,
                      onTap: () => onSegmentChanged(i),
                      compact: compact,
                      scrollable: false,
                      maxSegmentWidth: maxSegmentWidth,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// زر القطاع الداخلي (_SegmentTab) — private لهذا الملف فقط
// ─────────────────────────────────────────────────────────────────────────────
class _SegmentTab extends StatelessWidget {
  final CustomSegmentItem item;
  final bool isSelected;
  final VoidCallback onTap;
  final bool compact;
  final bool scrollable;
  final double maxSegmentWidth;

  const _SegmentTab({
    required this.item,
    required this.isSelected,
    required this.onTap,
    required this.compact,
    required this.scrollable,
    required this.maxSegmentWidth,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = Text(
      item.label,
      style: AppTypography.titleSmall.copyWith(
        color: isSelected ? colors.primary : colors.onSurfaceVariant,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
      ),
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
    );

    return CustomInteractiveBounce(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        constraints: const BoxConstraints(minHeight: 44),
        padding: EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
          horizontal: compact ? AppSpacing.xs : AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: isSelected ? colors.surface : Colors.transparent,
          borderRadius: AppRadius.mdRadius,
          boxShadow: isSelected ? AppElevation.level1(context) : null,
        ),
        child: Row(
          mainAxisSize: scrollable ? MainAxisSize.min : MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (item.icon != null) ...[
              Icon(
                item.icon,
                size: compact ? 14.r : 15.r,
                color: isSelected ? colors.primary : colors.onSurfaceVariant,
              ),
              AppSpacing.hXxs,
            ],
            if (scrollable)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxSegmentWidth),
                child: label,
              )
            else
              Flexible(child: label),
            if (item.count > 0) ...[
              AppSpacing.hXxs,
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 2.h,
                ),
                decoration: BoxDecoration(
                  color: item.highlightBadge
                      ? colors.warning.withValues(alpha: 0.15)
                      : (isSelected
                            ? colors.primary.withValues(alpha: 0.12)
                            : colors.onSurfaceVariant.withValues(alpha: 0.10)),
                  borderRadius: AppRadius.fullRadius,
                ),
                child: Text(
                  item.count > 99 ? '99+' : item.count.toString(),
                  style: AppTypography.labelSmall.copyWith(
                    color: item.highlightBadge
                        ? colors.warning
                        : (isSelected
                              ? colors.primary
                              : colors.onSurfaceVariant),
                    fontWeight: FontWeight.bold,
                    fontSize: 10.sp,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
