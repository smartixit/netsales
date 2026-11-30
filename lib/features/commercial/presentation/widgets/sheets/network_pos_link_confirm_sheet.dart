import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_preview_entity.dart';
import 'package:netsales/widgets/cards/custom_detail_info_section.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

/// ورقة المعاينة وتأكيد الارتباط التجاري بعد فحص رمز الدعوة.
class NetworkPosLinkConfirmSheet extends StatelessWidget {
  NetworkPosLinkConfirmSheet({
    super.key,
    required this.preview,
    required this.onConfirm,
    this.onCancel,
  }) : isSubmitting = false.obs;

  final NetworkPosLinkPreviewEntity preview;
  final Future<bool> Function() onConfirm;
  final VoidCallback? onCancel;
  final RxBool isSubmitting;

  /// عرض النافذة السفلية الموحدة للمعاينة والتأكيد.
  static Future<bool?> show({
    required NetworkPosLinkPreviewEntity preview,
    required Future<bool> Function() onConfirm,
  }) {
    return CustomBottomSheet.show<bool>(
      title: 'تأكيد الارتباط التجاري',
      subtitle: 'تم فحص وقراءة رمز الدعوة المشفر بنجاح',
      leadingIcon: Icons.link_rounded,
      child: NetworkPosLinkConfirmSheet(
        preview: preview,
        onConfirm: onConfirm,
        onCancel: () => Get.back<bool>(result: false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final statusPres = EnumPresentationRegistry.resolveNetworkStatus(
      preview.network.typedStatus,
      serverLabel: preview.network.statusLabel,
    );

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomDetailInfoSection(
              title: 'بيانات مزود الشبكة المعتمد',
              icon: Icons.verified_rounded,
              trailing: CustomStatusBadge(
                label: statusPres.label,
                tone: statusPres.tone,
                icon: statusPres.icon,
                isCompact: true,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Text(
                    preview.displayNetworkName,
                    softWrap: true,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
                ),
                CustomDetailInfoDivider(),
                CustomDetailInfoTile(
                  icon: Icons.tag_rounded,
                  label: 'المعرف المرجعي',
                  value: preview.displayNetworkReference,
                ),
                CustomDetailInfoDivider(),
                CustomDetailInfoTile(
                  icon: Icons.phone_outlined,
                  label: 'هاتف الدعم',
                  value: preview.displayNetworkPhone,
                ),
                CustomDetailInfoDivider(),
                CustomDetailInfoTile(
                  icon: Icons.location_on_outlined,
                  label: 'الموقع الجغرافي',
                  value: preview.displayNetworkLocation,
                ),
                CustomDetailInfoDivider(),
                CustomDetailInfoTile(
                  icon: Icons.timer_outlined,
                  label: 'صلاحية الدعوة',
                  value: preview.formattedExpiry,
                ),
              ],
            ),
            SizedBox(height: AppSpacing.lg),
            Obx(() {
              final submitting = isSubmitting.value;

              return Row(
                children: [
                  Expanded(
                    child: CustomButton.outline(
                      text: 'إلغاء',
                      size: AppButtonSize.medium,
                      shape: AppButtonShape.rounded,
                      enabled: !submitting,
                      onPressed: submitting
                          ? null
                          : (onCancel ?? () => Get.back<bool>(result: false)),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: CustomButton.primary(
                      text: 'تأكيد وإتمام الارتباط',
                      icon: Icons.check_circle_outline_rounded,
                      size: AppButtonSize.medium,
                      shape: AppButtonShape.rounded,
                      loading: submitting,
                      enabled: !submitting,
                      onPressed: submitting
                          ? null
                          : () async {
                              if (isSubmitting.value) return;
                              isSubmitting.value = true;

                              var confirmed = false;
                              try {
                                confirmed = await onConfirm();
                                if (confirmed) {
                                  Get.back<bool>(result: true);
                                }
                              } finally {
                                if (!confirmed) {
                                  isSubmitting.value = false;
                                }
                              }
                            },
                    ),
                  ),
                ],
              );
            }),
            SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
