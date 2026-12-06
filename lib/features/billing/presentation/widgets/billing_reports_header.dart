import 'package:flutter/material.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';

class BillingReportsHeader extends StatelessWidget {
  const BillingReportsHeader({
    required this.isExportingPdf,
    required this.isExportingCsv,
    required this.isLoading,
    required this.title,
    required this.subtitle,
    required this.onExportPdf,
    required this.onExportCsv,
    required this.onRefresh,
    required this.onBack,
    super.key,
  });

  final bool isExportingPdf;
  final bool isExportingCsv;
  final bool isLoading;
  final String title;
  final String subtitle;
  final VoidCallback onExportPdf;
  final VoidCallback onExportCsv;
  final VoidCallback onRefresh;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final english = title == 'Subscription reports';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomButton.text(
              text: english ? 'Back' : 'رجوع',
              prefix: Icons.arrow_back_rounded,
              onPressed: onBack,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleLarge),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: [
            CustomButton.outline(
              text: english ? 'Detailed PDF' : 'PDF تفصيلي',
              prefix: Icons.picture_as_pdf_outlined,
              loading: isExportingPdf,
              onPressed: isExportingPdf ? null : onExportPdf,
            ),
            CustomButton.outline(
              text: english ? 'Export CSV' : 'تصدير CSV',
              prefix: Icons.download_rounded,
              loading: isExportingCsv,
              onPressed: isLoading || isExportingCsv ? null : onExportCsv,
            ),
            CustomButton.outline(
              text: english ? 'Refresh' : 'تحديث',
              prefix: Icons.refresh_rounded,
              onPressed: isLoading ? null : onRefresh,
            ),
          ],
        ),
      ],
    );
  }
}
