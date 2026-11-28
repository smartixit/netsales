import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/dialogs/widgets/dialog_icon_header.dart';

/// شريط أزرار وإجراءات الحوار (DialogActionBar)
///
/// يدعم أزرار التأكيد والإلغاء الموحدة عبر فئات CustomButton السبع
/// دون أي استخدام لأزرار فلاتر الخام نهائياً.
class DialogActionBar extends StatelessWidget {
  final DialogType type;
  final String? confirmLabel;
  final String? cancelLabel;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final dynamic secondaryActionIcon;
  final bool autoCloseOnConfirm;

  const DialogActionBar({
    super.key,
    required this.type,
    this.confirmLabel,
    this.cancelLabel,
    this.onConfirm,
    this.onCancel,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.secondaryActionIcon,
    this.autoCloseOnConfirm = true,
  });

  @override
  Widget build(BuildContext context) {
    final hasConfirm = confirmLabel != null;
    final hasCancel =
        cancelLabel != null ||
        (!hasConfirm &&
            (type == DialogType.success ||
                type == DialogType.info ||
                type == DialogType.pending));

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. زر التأكيد الرئيسي أو التدميري
          if (hasConfirm)
            type == DialogType.danger
                ? CustomButton.danger(
                    text: confirmLabel,
                    width: double.infinity,
                    onPressed: () {
                      if (autoCloseOnConfirm) {
                        Get.back(result: true);
                      }
                      onConfirm?.call();
                    },
                  )
                : CustomButton.primary(
                    text: confirmLabel,
                    width: double.infinity,
                    onPressed: () {
                      if (autoCloseOnConfirm) {
                        Get.back(result: true);
                      }
                      onConfirm?.call();
                    },
                  ),

          if (hasConfirm && hasCancel) AppSpacing.vSm,

          // 2. زر الإلغاء أو التأكيد الثانوي الخفيف
          if (hasCancel)
            CustomButton.text(
              text:
                  cancelLabel ??
                  (type == DialogType.success ||
                          type == DialogType.info ||
                          type == DialogType.pending
                      ? 'حسناً'
                      : 'إلغاء'),
              width: double.infinity,
              foregroundColor: context.colors.onSurface.withValues(alpha: 0.6),
              onPressed: () {
                Get.back(result: false);
                onCancel?.call();
              },
            ),

          // 3. إجراء إضافي/ثانوي (مثل التواصل الهادئ مع الدعم الفني دون إغلاق الحوار)
          if (secondaryActionLabel != null) ...[
            if (hasConfirm || hasCancel) AppSpacing.vXs,
            CustomButton.text(
              text: secondaryActionLabel,
              icon: secondaryActionIcon,
              width: double.infinity,
              onPressed: onSecondaryAction,
            ),
          ],
        ],
      ),
    );
  }
}
