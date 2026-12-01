import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/services/date_picker_service.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_motion.dart';
import 'package:netsales/widgets/charts/analytics_hub/analytics_hub_models.dart';

/// شريط الفلترة الزمنية القابل لإعادة الاستخدام بأسلوب قيد المعتمد.
class CustomAnalyticsDateFilterBar extends StatelessWidget {
  const CustomAnalyticsDateFilterBar({
    super.key,
    required this.presets,
    required this.selectedPresetId,
    required this.onPresetSelected,
    this.onCustomRangeSelected,
    this.activeFilterLabel,
    this.isCustomFilterActive = false,
    this.isLoading = false,
    this.onResetFilter,
    this.customRangeInitialFrom,
    this.customRangeInitialTo,
    this.customRangePickerTitle = 'تحديد فترة التحليلات',
  });

  final List<AnalyticsDatePresetOption> presets;
  final String selectedPresetId;
  final ValueChanged<String> onPresetSelected;
  final void Function(DateTime from, DateTime to)? onCustomRangeSelected;
  final String? activeFilterLabel;
  final bool isCustomFilterActive;
  final bool isLoading;
  final VoidCallback? onResetFilter;
  final DateTime? customRangeInitialFrom;
  final DateTime? customRangeInitialTo;
  final String customRangePickerTitle;

  Future<void> _pickCustomRange(BuildContext context) async {
    await HapticFeedback.selectionClick();
    if (!context.mounted) return;
    final picked = await CustomDatePickerModal.showBottomSheet(
      context: context,
      mode: DatePickerSelectionMode.range,
      title: customRangePickerTitle,
      initialValue: [customRangeInitialFrom, customRangeInitialTo],
      lastDate: DateTime.now(),
    );
    if (picked == null || picked.isEmpty) return;
    final from = picked.first;
    final to = picked.length > 1 ? (picked[1] ?? from) : from;
    if (from == null || to == null) return;
    onCustomRangeSelected?.call(from, to);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              for (int i = 0; i < presets.length; i++) ...[
                if (i > 0) AppSpacing.hXs,
                _PresetChip(
                  option: presets[i],
                  isSelected: presets[i].id == selectedPresetId,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    if (presets[i].isCustomRange) {
                      _pickCustomRange(context);
                    } else {
                      onPresetSelected(presets[i].id);
                    }
                  },
                ),
              ],
            ],
          ),
        ),
        if (isCustomFilterActive || isLoading) ...[
          AppSpacing.vXs,
          AnimatedContainer(
            duration: AppMotion.duration(context, AppMotion.fast),
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.25),
                width: 0.8,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.filter_alt_rounded,
                  size: 13.sp,
                  color: colors.primary,
                ),
                AppSpacing.hXs,
                Expanded(
                  child: Text(
                    isLoading
                        ? 'جاري تحديث بيانات المخطط...'
                        : (activeFilterLabel ?? 'فترة مخصصة نشطة'),
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.w600,
                      color: colors.primary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isLoading)
                  SizedBox(
                    width: 12.w,
                    height: 12.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.8,
                      color: colors.primary,
                    ),
                  )
                else if (onResetFilter != null)
                  InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onResetFilter?.call();
                    },
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.close_rounded,
                            size: 13.sp,
                            color: colors.primary,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'إعادة تعيين',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final AnalyticsDatePresetOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: AnimatedContainer(
        duration: AppMotion.duration(context, AppMotion.fast),
        padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected
              ? colors.primary
              : colors.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: isSelected
                ? colors.primary
                : colors.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              option.icon,
              size: 13.sp,
              color: isSelected ? colors.onPrimary : colors.onSurfaceVariant,
            ),
            SizedBox(width: 5.w),
            Text(
              option.label,
              style: TextStyle(
                fontSize: 10.5.sp,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? colors.onPrimary : colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
