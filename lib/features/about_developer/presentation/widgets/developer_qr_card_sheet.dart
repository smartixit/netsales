import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/about_developer/presentation/controllers/about_developer_controller.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/qr/custom_qr_code.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

class DeveloperQrCardSheet extends StatelessWidget {
  const DeveloperQrCardSheet({super.key, required this.controller});

  final AboutDeveloperController controller;

  static Future<void> show(AboutDeveloperController controller) {
    return CustomBottomSheet.show<void>(
      title: 'بطاقة الأعمال الرقمية (QR)',
      subtitle:
          'امسح الرمز لحفظ بيانات التواصل الرسمية لشركة ${controller.profile.companyName}',
      leadingIcon: Icons.qr_code_2_rounded,
      scrollable: true,
      maxHeightFactor: 0.85,
      maxWidth: 460,
      child: DeveloperQrCardSheet(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(
              color: colors.primary.withValues(alpha: 0.25),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.primary.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: CustomQrCode(
            data: controller.profile.vCardData,
            size: 184,
            semanticsLabel: 'رمز QR لبيانات التواصل مع ${controller.profile.companyName}',
          ),
        ),
        AppSpacing.vMd,
        Text(
          controller.profile.companyName,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        AppSpacing.vXxs,
        Text(
          '${controller.profile.phone} • ${controller.profile.email}',
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        AppSpacing.vLg,
        SizedBox(
          width: double.infinity,
          child: CustomButton.primary(
            text: 'نسخ بيانات التواصل',
            prefix: Icons.copy_rounded,
            onPressed: controller.copyContactCardSummary,
          ),
        ),
      ],
    );
  }
}
