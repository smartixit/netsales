import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/form_validators.dart';
import 'package:netsales/features/wallet/presentation/controllers/pos_wallet_statement_controller.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/indicators/custom_segmented_bar.dart';
import 'package:netsales/widgets/inputs/custom_amount_field.dart';
import 'package:netsales/widgets/inputs/custom_text_field.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

/// نموذج موحد لتسجيل حركة مالية في محفظة نقطة البيع.
class PosWalletRecordSheet extends StatelessWidget {
  const PosWalletRecordSheet({
    required this.controller,
    required this.availableActions,
    super.key,
  });

  final PosWalletStatementController controller;
  final List<PosWalletRecordAction> availableActions;

  static Future<void> show(
    BuildContext context,
    PosWalletStatementController controller,
  ) async {
    if (controller.isSubmittingRecord.value) return;

    final availableActions = controller.availableRecordActions;
    if (availableActions.isEmpty) {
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

    controller.prepareRecordSheet();

    await CustomBottomSheet.show<void>(
      title: 'إضافة سجل مالي',
      subtitle: 'حدد نوع الحركة ثم أدخل بياناتها',
      leadingIcon: Icons.add_card_rounded,
      maxHeightFactor: 0.82,
      scrollable: true,
      child: PosWalletRecordSheet(
        controller: controller,
        availableActions: availableActions,
      ),
      stickyFooter: Obx(
        () {
          final isSubmitting = controller.isSubmittingRecord.value;
          final hasSelectedAction =
              controller.selectedRecordAction.value != null;

          return Padding(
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
                    onPressed: isSubmitting ? null : () => Get.back<void>(),
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: CustomButton.primary(
                    text: 'تأكيد الحركة',
                    prefix: Icons.check_rounded,
                    loading: isSubmitting,
                    enabled: !isSubmitting && hasSelectedAction,
                    onPressed: () async {
                      final success = await controller.submitRecord();
                      if (success) Get.back<void>();
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Obx(() {
      final action = controller.selectedRecordAction.value;
      if (action == null) return const SizedBox.shrink();

      final actionDescription = switch (action) {
        PosWalletRecordAction.deposit =>
          'سيضاف المبلغ إلى رصيد نقطة البيع ويُنشأ قيد إيداع.',
        PosWalletRecordAction.withdraw =>
          'سيخصم المبلغ من رصيد نقطة البيع وفق السقف الائتماني المعتمد.',
        PosWalletRecordAction.transferFromNetwork =>
          'سيخصم المبلغ من خزينة الشبكة ويضاف إلى نقطة البيع مع إنشاء القيدين المرتبطين.',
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
              if (availableActions.length > 1)
                CustomSegmentedBar(
                  selectedIndex: availableActions.indexOf(action),
                  onSegmentChanged: (index) =>
                      controller.selectRecordAction(availableActions[index]),
                  scrollable: true,
                  compact: true,
                  minSegmentWidth: 120,
                  maxSegmentWidth: 184,
                  items: [
                    for (final availableAction in availableActions)
                      CustomSegmentItem(
                        label: switch (availableAction) {
                          PosWalletRecordAction.deposit => 'إيداع مباشر',
                          PosWalletRecordAction.withdraw => 'سحب مباشر',
                          PosWalletRecordAction.transferFromNetwork =>
                            'تغذية من خزينة الشبكة',
                        },
                        icon: switch (availableAction) {
                          PosWalletRecordAction.deposit =>
                            Icons.south_west_rounded,
                          PosWalletRecordAction.withdraw =>
                            Icons.north_east_rounded,
                          PosWalletRecordAction.transferFromNetwork =>
                            Icons.account_balance_rounded,
                        },
                      ),
                  ],
                )
              else
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    switch (action) {
                      PosWalletRecordAction.deposit => 'إيداع مباشر',
                      PosWalletRecordAction.withdraw => 'سحب مباشر',
                      PosWalletRecordAction.transferFromNetwork =>
                        'تغذية من خزينة الشبكة',
                    },
                    style: AppTypography.titleSmall.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              SizedBox(height: AppSpacing.md),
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
                        actionDescription,
                        style: AppTypography.bodySmall.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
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
    });
  }
}
