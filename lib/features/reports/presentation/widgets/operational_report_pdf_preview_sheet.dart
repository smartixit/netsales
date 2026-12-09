import 'package:document_engine/document_engine_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_document_preview.dart';
import 'package:netsales/features/reports/presentation/mappers/operational_report_document_artifact_mapper.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';

/// معاينة المحتوى الدلالي ثم ملف PDF النهائي الناتج من نفس اللقطة.
class OperationalReportPdfPreviewSheet extends StatelessWidget {
  const OperationalReportPdfPreviewSheet({
    required this.preview,
    required this.title,
    required this.onSave,
    required this.onShare,
    required this.onPrint,
    super.key,
  });

  final OperationalReportDocumentPreview preview;
  final String title;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback onPrint;

  static Future<void> show(
    BuildContext context, {
    required OperationalReportDocumentPreview preview,
    required String title,
    required VoidCallback onSave,
    required VoidCallback onShare,
    required VoidCallback onPrint,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => OperationalReportPdfPreviewSheet(
      preview: preview,
      title: title,
      onSave: onSave,
      onShare: onShare,
      onPrint: onPrint,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DefaultTabController(
      length: 2,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.88,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xs,
              ),
              child: Column(
                children: [
                  Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: colors.outlineVariant,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                  AppSpacing.vSm,
                  Row(
                    children: [
                      Icon(
                        Icons.description_outlined,
                        color: colors.primary,
                        size: 20.r,
                      ),
                      AppSpacing.hXs,
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleMedium.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            TabBar(
              labelColor: colors.primary,
              unselectedLabelColor: colors.onSurfaceVariant,
              indicatorColor: colors.primary,
              labelStyle: AppTypography.labelMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
              tabs: const [
                Tab(text: 'محتوى المستند'),
                Tab(text: 'ملف PDF النهائي'),
              ],
            ),
            Divider(
              height: 1,
              color: colors.outlineVariant.withValues(alpha: 0.4),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  DocumentSnapshotPreview(
                    snapshot: preview.snapshot,
                    template: preview.template,
                    branding: preview.branding,
                    padding: EdgeInsets.all(AppSpacing.sm),
                  ),
                  DocumentArtifactPreview(
                    artifact:
                        OperationalReportDocumentArtifactMapper.toDocumentEngineArtifact(
                          preview.artifact,
                        ),
                    title: title,
                    padding: EdgeInsets.all(AppSpacing.sm),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.md + MediaQuery.of(context).padding.bottom,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                border: Border(
                  top: BorderSide(
                    color: colors.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: CustomButton.primary(
                      text: 'حفظ',
                      prefix: Icons.save_alt_rounded,
                      size: AppButtonSize.small,
                      onPressed: () {
                        Navigator.of(context).pop();
                        onSave();
                      },
                    ),
                  ),
                  AppSpacing.hXs,
                  Expanded(
                    child: CustomButton.secondary(
                      text: 'مشاركة',
                      prefix: Icons.share_outlined,
                      size: AppButtonSize.small,
                      onPressed: () {
                        Navigator.of(context).pop();
                        onShare();
                      },
                    ),
                  ),
                  AppSpacing.hXs,
                  Expanded(
                    child: CustomButton.outline(
                      text: 'طباعة',
                      prefix: Icons.print_outlined,
                      size: AppButtonSize.small,
                      onPressed: () {
                        Navigator.of(context).pop();
                        onPrint();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
