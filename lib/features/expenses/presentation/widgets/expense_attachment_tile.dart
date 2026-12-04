import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/expenses/domain/entities/expense_attachment_entity.dart';
import 'package:netsales/widgets/images/custom_cached_image.dart';

/// مصغّر مرفق المصروف بنمط معرض الوسائط المستخدم في Qayd.
class ExpenseAttachmentTile extends StatelessWidget {
  const ExpenseAttachmentTile({
    super.key,
    required this.attachment,
    required this.onTap,
  });

  final ExpenseAttachmentEntity attachment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final mime = attachment.attachmentMime.toLowerCase();
    final name = attachment.attachmentName.toLowerCase();
    final isImage = attachment.isImage || mime.startsWith('image/');
    final isPdf = attachment.isPdf || mime.contains('pdf') || name.endsWith('.pdf');
    final isSpreadsheet = mime.contains('spreadsheet') ||
        mime.contains('excel') ||
        name.endsWith('.xlsx') ||
        name.endsWith('.xls') ||
        name.endsWith('.csv');

    final url = attachment.fileUrl?.trim() ?? '';
    final iconColor = isPdf
        ? colors.error
        : (isSpreadsheet ? colors.primary : colors.secondary);
    final icon = isPdf
        ? Icons.picture_as_pdf_rounded
        : (isSpreadsheet
            ? Icons.table_chart_rounded
            : Icons.insert_drive_file_rounded);

    return Semantics(
      button: true,
      label: attachment.attachmentName,
      child: GestureDetector(
        onTap: url.isEmpty ? null : onTap,
        child: Container(
          width: 72.w,
          height: 72.w,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: isImage
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    CustomCachedImage(
                      url: url,
                      width: 72.w,
                      height: 72.w,
                      fit: BoxFit.cover,
                      fallback: _buildImageFallback(colors),
                    ),
                    Positioned(
                      bottom: AppSpacing.xs,
                      left: AppSpacing.xs,
                      child: Container(
                        padding: EdgeInsets.all(2.5.r),
                        decoration: const BoxDecoration(
                          color: Color(0x99000000),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.fullscreen_rounded,
                          size: 13.r,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                )
              : _AttachmentDocumentThumbnail(
                  name: attachment.attachmentName,
                  icon: icon,
                  iconColor: iconColor,
                ),
        ),
      ),
    );
  }

  Widget _buildImageFallback(AppColors colors) {
    return ColoredBox(
      color: colors.surfaceContainer,
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          size: 24.r,
          color: colors.onSurfaceVariant.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}

class _AttachmentDocumentThumbnail extends StatelessWidget {
  const _AttachmentDocumentThumbnail({
    required this.name,
    required this.icon,
    required this.iconColor,
  });

  final String name;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ColoredBox(
      color: colors.surfaceContainerHigh,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 26.r),
            AppSpacing.vXxs,
            Text(
              name,
              style: AppTypography.labelSmall.copyWith(
                fontSize: 9.5.r,
                color: colors.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
