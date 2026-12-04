import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_elevation.dart';
import 'package:netsales/core/themes/app_motion.dart';

/// Reusable date/audit section matching Qayd's detail-information presentation.
///
/// Expansion remains controlled by the owning GetX controller; this widget
/// intentionally has no local mutable state.
class CustomDocumentAuditSection extends StatelessWidget {
  const CustomDocumentAuditSection({
    super.key,
    required this.entries,
    required this.isExpanded,
    required this.onToggle,
    this.title = 'سجل التواريخ والتدقيق',
    this.expandLabel = 'عرض السجل',
    this.collapseLabel = 'إخفاء السجل',
  });

  final List<CustomDocumentAuditEntry> entries;
  final bool isExpanded;
  final VoidCallback onToggle;
  final String title;
  final String expandLabel;
  final String collapseLabel;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }

    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppRadius.lg);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDark ? colors.surfaceContainerLow : colors.surface,
        borderRadius: radius,
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
          width: 0.8,
        ),
        boxShadow: AppElevation.level1(context),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onToggle,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Semantics(
                    button: true,
                    hint: isExpanded ? collapseLabel : expandLabel,
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(6.r),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Icon(
                            Icons.history_rounded,
                            size: 16.sp,
                            color: colors.primary,
                          ),
                        ),
                        AppSpacing.hMd,
                        Expanded(
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0,
                          duration: AppMotion.duration(
                            context,
                            AppMotion.normal,
                          ),
                          curve: AppMotion.standard,
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 20.sp,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Divider(
              height: 1,
              thickness: 1,
              color: colors.outlineVariant.withValues(alpha: 0.25),
            ),
            AnimatedSize(
              alignment: Alignment.topCenter,
              duration: AppMotion.duration(context, AppMotion.normal),
              curve: AppMotion.standard,
              child: isExpanded
                  ? Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var index = 0; index < entries.length; index++)
                            if (index == 0)
                              _CustomDocumentAuditRow(entry: entries[index])
                            else ...[
                              Divider(
                                height: 14.h,
                                thickness: 0.8,
                                color: colors.outlineVariant.withValues(
                                  alpha: 0.22,
                                ),
                              ),
                              _CustomDocumentAuditRow(entry: entries[index]),
                            ],
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

/// A presentation-ready date/audit row; formatting remains the caller's job.
class CustomDocumentAuditEntry {
  const CustomDocumentAuditEntry({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;
}

class _CustomDocumentAuditRow extends StatelessWidget {
  const _CustomDocumentAuditRow({required this.entry});

  final CustomDocumentAuditEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            entry.icon,
            size: 16.sp,
            color: colors.onSurfaceVariant.withValues(alpha: 0.8),
          ),
          AppSpacing.hMd,
          Expanded(
            child: Text(
              entry.label,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          AppSpacing.hMd,
          Flexible(
            child: Text(
              entry.value,
              textAlign: TextAlign.start,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
