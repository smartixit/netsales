import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/form_validators.dart';
import 'package:netsales/features/wallet/presentation/controllers/pos_wallet_statement_controller.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/dialogs/custom_dialog.dart';
import 'package:netsales/widgets/inputs/custom_amount_field.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

/// واجهة إدارة سقف التسهيل الائتماني لمحفظة نقطة البيع.
class PosWalletCreditLimitSheet extends StatelessWidget {
  const PosWalletCreditLimitSheet({
    required this.controller,
    super.key,
  });

  final PosWalletStatementController controller;

  static Future<void> show(
    BuildContext context,
    PosWalletStatementController controller,
  ) async {
    final wallet = controller.wallet.value;
    if (wallet == null || !controller.canManageCreditLimit) return;
    controller.creditLimitController.text =
        wallet.creditLimit?.toStringAsFixed(2) ?? '';

    await CustomBottomSheet.show<void>(
      title: 'إدارة السقف الائتماني',
      subtitle: 'تحديد حد المديونية المسموح به لنقطة البيع من هذه الشبكة.',
      leadingIcon: Icons.credit_score_rounded,
      maxHeightFactor: 0.72,
      scrollable: true,
      child: PosWalletCreditLimitSheet(controller: controller),
      stickyFooter: Obx(
        () => Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.cardPadding,
            right: AppSpacing.cardPadding,
            bottom: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: CustomButton.outline(
                  text: 'إلغاء',
                  onPressed: controller.isUpdatingCreditLimit.value
                      ? null
                      : () => Get.back<void>(),
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: CustomButton.primary(
                  text: 'حفظ السقف',
                  prefix: Icons.check_rounded,
                  loading: controller.isUpdatingCreditLimit.value,
                  enabled: !controller.isUpdatingCreditLimit.value,
                  onPressed: () async {
                    if (await controller.submitCreditLimit()) {
                      Get.back<void>();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wallet = controller.wallet.value!;
    final colors = context.colors;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.cardPadding,
        AppSpacing.md,
        AppSpacing.cardPadding,
        AppSpacing.md,
      ),
      child: Form(
        key: controller.creditLimitFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colors.outlineVariant.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'المديونية الحالية',
                    style: AppTypography.labelMedium.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  AppSpacing.vXs,
                  Text(
                    '${wallet.currentDebt.toStringAsFixed(2)} ${wallet.currencyCode}',
                    style: AppTypography.titleMedium.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  AppSpacing.vXs,
                  Text(
                    'لا يمكن ضبط السقف بأقل من المديونية القائمة. يتحقق الخادم من ذلك قبل اعتماد التغيير.',
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.vMd,
            CustomAmountField(
              controller: controller.creditLimitController,
              label: 'السقف الائتماني',
              hint: 'أدخل الحد المعتمد',
              decimalPlaces: 2,
              showCurrency: true,
              validator: FormValidators.amountValidator(
                fieldName: 'السقف الائتماني',
                minValue: 0,
              ),
            ),
            if (wallet.creditLimit != null) ...[
              AppSpacing.vSm,
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => Get.dialog<void>(
                    CustomDialog.confirmation(
                      title: 'إلغاء التسهيل الائتماني',
                      message:
                          'سيتم إلغاء السقف الائتماني. لا يمكن تنفيذ ذلك إذا كانت على نقطة البيع مديونية قائمة.',
                      confirmLabel: 'إلغاء التسهيل',
                      onConfirm: () async {
                        if (await controller.updateCreditLimit(null)) {
                          Get.back<void>();
                        }
                      },
                    ),
                  ),
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                  label: const Text('إلغاء التسهيل الائتماني'),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.error,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
