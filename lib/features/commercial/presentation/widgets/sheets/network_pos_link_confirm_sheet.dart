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
class NetworkPosLinkConfirmSheet extends StatefulWidget {
  const NetworkPosLinkConfirmSheet({
    super.key,
    required this.preview,
    required this.onConfirm,
    this.onCancel,
  });

  final NetworkPosLinkPreviewEntity preview;
  final Future<bool> Function() onConfirm;
  final VoidCallback? onCancel;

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
  State<NetworkPosLinkConfirmSheet> createState() =>
      _NetworkPosLinkConfirmSheetState();
}

class _NetworkPosLinkConfirmSheetState
    extends State<NetworkPosLinkConfirmSheet> {
  bool _isSubmitting = false;

  Future<void> _confirm() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    var confirmed = false;
    try {
      confirmed = await widget.onConfirm();
    } finally {
      if (mounted && !confirmed) {
        setState(() => _isSubmitting = false);
      }
    }

    if (confirmed && mounted) {
      Get.back<bool>(result: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final statusPres = EnumPresentationRegistry.resolveNetworkStatus(
      widget.preview.network.typedStatus,
      serverLabel: widget.preview.network.statusLabel,
    );

    return Padding(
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
                  widget.preview.displayNetworkName,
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
                value: widget.preview.displayNetworkReference,
              ),
              CustomDetailInfoDivider(),
              CustomDetailInfoTile(
                icon: Icons.phone_outlined,
                label: 'هاتف الدعم',
                value: widget.preview.displayNetworkPhone,
              ),
              CustomDetailInfoDivider(),
              CustomDetailInfoTile(
                icon: Icons.location_on_outlined,
                label: 'الموقع الجغرافي',
                value: widget.preview.displayNetworkLocation,
              ),
              CustomDetailInfoDivider(),
              CustomDetailInfoTile(
                icon: Icons.timer_outlined,
                label: 'صلاحية الدعوة',
                value: widget.preview.formattedExpiry,
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: CustomButton.outline(
                  text: 'إلغاء',
                  size: AppButtonSize.medium,
                  shape: AppButtonShape.rounded,
                  enabled: !_isSubmitting,
                  onPressed: _isSubmitting
                      ? null
                      : (widget.onCancel ?? () => Get.back<bool>(result: false)),
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 2,
                child: CustomButton.primary(
                  text: _isSubmitting
                      ? 'جارٍ تأكيد الارتباط...'
                      : 'تأكيد وإتمام الارتباط',
                  icon: Icons.check_circle_outline_rounded,
                  size: AppButtonSize.medium,
                  shape: AppButtonShape.rounded,
                  loading: _isSubmitting,
                  enabled: !_isSubmitting,
                  onPressed: _isSubmitting ? null : _confirm,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
