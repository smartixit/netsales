import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/cards/custom_card_accordion.dart';
import 'package:netsales/widgets/cards/custom_info_list_tile.dart';

/// Reusable audit/date section for document detail screens.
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

    return CustomCardAccordion(
      title: title,
      icon: Icons.history_rounded,
      isExpanded: isExpanded,
      onToggle: onToggle,
      expandLabel: expandLabel,
      collapseLabel: collapseLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < entries.length; index++) ...[
            if (index > 0)
              Divider(
                height: AppSpacing.md,
                color: colors.outlineVariant.withValues(alpha: 0.35),
              ),
            CustomInfoListTile(
              minHeight: 58.h,
              leading: Icon(
                entries[index].icon,
                size: 18.r,
                color: colors.primary,
              ),
              title: Text(
                entries[index].label,
                style: AppTypography.bodySmall.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              subtitle: Text(
                entries[index].value,
                style: AppTypography.titleSmall.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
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
