import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/reports/presentation/controllers/operational_reports_controller.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

/// Keeps the asynchronous CSV export lifecycle visible after the request returns.
class OperationalReportExportStatusPanel extends StatelessWidget {
  const OperationalReportExportStatusPanel({
    required this.controller,
    super.key,
  });

  final OperationalReportsController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Obx(() {
      final job = controller.exportJob.value;
      if (job == null) return const SizedBox.shrink();

      final statusLabel = job.statusLabel ??
          switch (job.status.toUpperCase()) {
            'QUEUED' => 'قيد الانتظار',
            'PROCESSING' => 'قيد التجهيز',
            'READY' => 'جاهز للتنزيل',
            'FAILED' => 'فشل التجهيز',
            'EXPIRED' => 'انتهت الصلاحية',
            _ => 'حالة غير معروفة',
          };
      final statusColor = job.isFailed || job.isExpired
          ? colors.error
          : job.isReady
              ? colors.success
              : colors.primary;
      final metadata = <String>[
        if (job.recordCount != null) job.recordCount.toString() + ' سجل',
        if (job.artifactSize != null) job.artifactSize.toString() + ' بايت',
      ];

      return Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.sm),
        child: CustomSurfaceCard(
          padding: EdgeInsets.all(AppSpacing.sm),
          borderColor: statusColor.withValues(alpha: 0.28),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  job.isReady
                      ? Icons.file_download_done_outlined
                      : job.isFailed || job.isExpired
                          ? Icons.info_outline_rounded
                          : Icons.pending_actions_rounded,
                  size: 18,
                  color: statusColor,
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.reportTypeLabel ?? 'تصدير التقرير',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelLarge.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        statusLabel,
                        if (metadata.isNotEmpty) metadata.join(' • '),
                      ].join(' • '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.hXs,
              if (job.isPending)
                CustomButton.outline(
                  text: 'تحديث',
                  prefix: Icons.refresh_rounded,
                  size: AppButtonSize.small,
                  loading: controller.isCheckingExport.value,
                  onPressed: controller.isCheckingExport.value
                      ? null
                      : () => controller.refreshExportStatus(),
                )
              else if (job.isReady)
                CustomButton.primary(
                  text: job.isDownloaded ? 'تنزيل مجدداً' : 'تنزيل الملف',
                  prefix: Icons.download_rounded,
                  size: AppButtonSize.small,
                  loading: controller.isCheckingExport.value,
                  onPressed: controller.isCheckingExport.value
                      ? null
                      : () => controller.refreshExportStatus(),
                )
              else
                CustomButton.outline(
                  text: 'تصدير جديد',
                  prefix: Icons.refresh_rounded,
                  size: AppButtonSize.small,
                  onPressed: controller.isExportActionRunning.value
                      ? null
                      : controller.requestExport,
                ),
            ],
          ),
        ),
      );
    });
  }
}
