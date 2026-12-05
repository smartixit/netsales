import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/form_validators.dart';
import 'package:netsales/features/wallet/presentation/controllers/pos_wallet_statement_controller.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/inputs/custom_amount_field.dart';
import 'package:netsales/widgets/inputs/custom_text_field.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

/// تدفق تسجيل حركة مالية في محفظة نقطة البيع.
class PosWalletRecordSheet extends StatelessWidget {
  const PosWalletRecordSheet({
    required this.controller,
    required this.action,
    super.key,
  });

  final PosWalletStatementController controller;
  final PosWalletRecordAction action;

  static Future<void> show(
    BuildContext context,
    PosWalletStatementController controller,
  ) async {
    final canDeposit = PermissionService.to.can(
      AppPermissions.posWalletsDeposit,
    );
    final canWithdraw = PermissionService.to.can(
      AppPermissions.posWalletsWithdraw,
    );
    final canTransfer = PermissionService.to.can(
      AppPermissions.posWalletsTransferFromNetwork,
    );

    if (!canDeposit && !canWithdraw && !canTransfer) {
      await CustomBottomSheet.show<void>(
        title: 'إضافة سجل مالي',
        leadingIcon: Icons.lock_outline_rounded,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Text(
            'لا تملك صلاحية تنفيذ أي من الحركات المالية المتاحة على هذه المحفظة.',
            style: AppTypography.bodyMedium.copyWith(
              color: context.colors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ),
      );
      return;
    }

    final selectedAction = await CustomBottomSheet.show<PosWalletRecordAction>(
      title: 'إضافة سجل مالي',
      subtitle: 'اختر نوع الحركة التي تريد تسجيلها',
      leadingIcon: Icons.add_card_rounded,
      scrollable: true,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.cardPadding,
          AppSpacing.md,
          AppSpacing.cardPadding,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (canDeposit)
              CustomButton.secondary(
                text: 'إيداع مباشر',
                prefix: Icons.south_west_rounded,
                width: double.infinity,
                onPressed: () => Get.back<PosWalletRecordAction>(
                  result: PosWalletRecordAction.deposit,
                ),
              ),
            if (canWithdraw) ...[
              SizedBox(height: AppSpacing.sm),
              CustomButton.secondary(
                text: 'سحب مباشر',
                prefix: Icons.north_east_rounded,
                width: double.infinity,
                onPressed: () => Get.back<PosWalletRecordAction>(
                  result: PosWalletRecordAction.withdraw,
                ),
              ),
            ],
            if (canTransfer) ...[
              SizedBox(height: AppSpacing.sm),
              CustomButton.secondary(
                text: 'تغذية من خزينة الشبكة',
                prefix: Icons.account_balance_rounded,
                width: double.infinity,
                onPressed: () => Get.back<PosWalletRecordAction>(
                  result: PosWalletRecordAction.transferFromNetwork,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (selectedAction != null) {
      await _showForm(controller, selectedAction);
    }
  }

  static Future<void> _showForm(
    PosWalletStatementController controller,
    PosWalletRecordAction action,
  ) async {
    controller.recordAmountController.clear();
    controller.recordStatementController.clear();

    final title = switch (action) {
      PosWalletRecordAction.deposit => 'إيداع مباشر',
      PosWalletRecordAction.withdraw => 'سحب مباشر',
      PosWalletRecordAction.transferFromNetwork => 'تغذية من خزينة الشبكة',
    };
    final description = switch (action) {
      PosWalletRecordAction.deposit =>
        'سيضاف المبلغ إلى رصيد نقطة البيع ويُنشأ قيد إيداع.',
      PosWalletRecordAction.withdraw =>
        'سيخصم المبلغ من رصيد نقطة البيع وفق السقف الائتماني المعتمد.',
      PosWalletRecordAction.transferFromNetwork =>
        'سيخصم المبلغ من خزينة الشبكة ويضاف إلى نقطة البيع مع إنشاء القيدين المرتبطين.',
    };

    await CustomBottomSheet.show<void>(
      title: title,
      subtitle: description,
      leadingIcon: Icons.receipt_long_rounded,
      maxHeightFactor: 0.78,
      scrollable: true,
      child: PosWalletRecordSheet(
        controller: controller,
        action: action,
      ),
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
                  onPressed: controller.isSubmittingRecord.value
                      ? null
                      : () => Get.back<void>(),
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: CustomButton.primary(
                  text: 'تأكيد الحركة',
                  prefix: Icons.check_rounded,
                  loading: controller.isSubmittingRecord.value,
                  enabled: !controller.isSubmittingRecord.value,
                  onPressed: () async {
                    final success = await controller.submitRecord(action);
                    if (success) {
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
    final colors = context.colors;
    final balanceLabel = switch (action) {
      PosWalletRecordAction.deposit => 'سيتم زيادة رصيد المحفظة',
      PosWalletRecordAction.withdraw => 'سيتم تخفيض رصيد المحفظة',
      PosWalletRecordAction.transferFromNetwork =>
        'سيتم تسجيل التحويل في دفتر المحفظتين',
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.cardPadding,
        AppSpacing.md,
        AppSpacing.cardPadding,
        AppSpacing.md,
      ),
      child: Form(
        key: controller.recordFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: colors.primary.withValues(alpha: 0.12),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    color: colors.primary,
                    size: 22.r,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      balanceLabel,
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.md),
            CustomAmountField(
              controller: controller.recordAmountController,
              label: 'المبلغ',
              hint: '0.00',
              decimalPlaces: 2,
              showCurrency: true,
              validator: FormValidators.amountValidator(
                fieldName: 'المبلغ',
                minValue: 0.01,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            CustomTextField(
              controller: controller.recordStatementController,
              label: 'بيان الحركة',
              hint: 'اكتب سبب الحركة أو تفاصيلها',
              minLines: 2,
              maxLines: 3,
              textInputAction: TextInputAction.newline,
              validator: FormValidators.required(fieldName: 'بيان الحركة'),
              isRequired: true,
            ),
            SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}
