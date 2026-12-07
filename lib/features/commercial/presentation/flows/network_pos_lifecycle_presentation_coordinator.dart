import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/features/catalog/domain/entities/package_pos_discount_entity.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_agreement_entity.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/dialogs/custom_dialog.dart';
import 'package:netsales/widgets/inputs/custom_dropdown.dart';
import 'package:netsales/widgets/inputs/custom_text_field.dart';
import 'package:netsales/widgets/pickers/custom_date_picker_field.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// Owns lifecycle sheets, dialogs, and form presentation; the controller remains UI-widget agnostic.
class NetworkPosLifecyclePresentationCoordinator {
  const NetworkPosLifecyclePresentationCoordinator(this.controller);

  final NetworkPosLifecycleController controller;

  void openDiscountEditor({PackagePosDiscountEntity? discount}) {
    if (discount == null && !controller.canCreateDiscount) return;
    if (discount == null && controller.packages.isEmpty) {
      CustomSnackbar.show(
        title: 'لا توجد باقات',
        message: 'لا توجد باقات نشطة في الشبكة لتخصيص خصم عليها.',
        type: SnackType.warning,
      );
      return;
    }
    if (discount != null && !controller.canEditDiscount) return;

    controller.selectedPackageId.value = discount?.packageId;
    controller.discountCashController.text =
        discount?.discountCash.toString() ?? '';
    controller.discountCreditController.text =
        discount?.discountCredit.toString() ?? '';
    controller.setDiscountStartDate(discount?.startDate);
    controller.setDiscountEndDate(discount?.endDate);

    CustomBottomSheet.show<void>(
      title: discount == null ? 'تخصيص خصم للباقة' : 'تعديل خصم نقطة البيع',
      subtitle: discount == null
          ? 'خصم خاص بهذه العلاقة دون التأثير على بقية نقاط البيع'
          : controller.packageNameFor(discount.packageId),
      leadingIcon: Icons.local_offer_outlined,
      scrollable: true,
      maxHeightFactor: 0.88,
      maxWidth: 620,
      actions: [
        Expanded(
          child: CustomButton.outline(
            text: 'إلغاء',
            onPressed: () => Get.back<void>(),
          ),
        ),
        AppSpacing.hSm,
        Expanded(
          flex: 2,
          child: Obx(
            () => CustomButton.primary(
              text: 'حفظ الخصم',
              loading: controller.isSavingDiscount.value,
              onPressed: () => controller.saveDiscount(discount: discount),
            ),
          ),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (discount == null) ...[
            CustomDropdown<int>(
              label: 'الباقة',
              hint: 'اختر الباقة',
              rxValue: controller.selectedPackageId,
              items: controller.packages
                  .map(
                    (item) => DropdownItem<int>(
                      value: item.packageId,
                      child: Text(item.packageName),
                    ),
                  )
                  .toList(growable: false),
            ),
            AppSpacing.vSm,
          ],
          _LifecycleSheetTextField(
            controller: controller.discountCashController,
            label: 'نسبة الخصم النقدي %',
          ),
          _LifecycleSheetTextField(
            controller: controller.discountCreditController,
            label: 'نسبة الخصم الآجل %',
          ),
          Obx(
            () => CustomDatePickerField(
              label: 'بداية السريان (اختياري)',
              hint: 'اختر تاريخ ووقت البداية',
              enableTime: true,
              value: controller.discountStartDate.value == null
                  ? const []
                  : [controller.discountStartDate.value],
              onChanged: (dates) => controller.setDiscountStartDate(
                dates.isEmpty ? null : dates.first,
              ),
            ),
          ),
          AppSpacing.vSm,
          Obx(
            () => CustomDatePickerField(
              label: 'نهاية السريان (اختياري)',
              hint: 'اختر تاريخ ووقت النهاية',
              enableTime: true,
              value: controller.discountEndDate.value == null
                  ? const []
                  : [controller.discountEndDate.value],
              onChanged: (dates) => controller.setDiscountEndDate(
                dates.isEmpty ? null : dates.first,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> deleteDiscount(PackagePosDiscountEntity discount) async {
    if (!controller.canDeleteDiscount || controller.isSavingDiscount.value) {
      return;
    }
    final confirmed = await CustomDialog.confirmation(
      title: 'حذف الخصم',
      message:
          'سيتم حذف الخصم المخصص لهذه الباقة من العلاقة. لن يتم حذف الباقة أو بيانات نقطة البيع.',
      confirmLabel: 'حذف الخصم',
      onConfirm: () {},
    ).showDialog();
    if (confirmed != true) return;
    await controller.deleteDiscount(discount);
  }

  void openDraftEditor({NetworkPosAgreementEntity? agreement}) {
    if (!controller.canManageAgreements) return;
    controller.titleController.text = agreement?.title ?? '';
    controller.referenceController.text = agreement?.reference ?? '';
    controller.termsController.text = agreement?.terms ?? '';
    controller.setAgreementStartDate(
      controller.tryParseDate(agreement?.startsAt),
    );
    controller.setAgreementEndDate(
      controller.tryParseDate(agreement?.endsAt),
    );

    CustomBottomSheet.show<void>(
      title: agreement == null
          ? 'إنشاء مسودة اتفاقية'
          : 'تعديل مسودة الاتفاقية',
      subtitle: 'حدد عنوان الاتفاقية وبنودها وفترة السريان',
      leadingIcon: Icons.description_outlined,
      scrollable: true,
      maxHeightFactor: 0.9,
      maxWidth: 640,
      actions: [
        Expanded(
          child: CustomButton.outline(
            text: 'إلغاء',
            onPressed: () => Get.back<void>(),
          ),
        ),
        AppSpacing.hSm,
        Expanded(
          flex: 2,
          child: Obx(
            () => CustomButton.primary(
              text: 'حفظ المسودة',
              loading: controller.isSaving.value,
              onPressed: () => controller.saveDraft(agreement: agreement),
            ),
          ),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LifecycleSheetTextField(
            controller: controller.titleController,
            label: 'عنوان الاتفاقية',
          ),
          _LifecycleSheetTextField(
            controller: controller.referenceController,
            label: 'المرجع (اختياري)',
            required: false,
          ),
          _LifecycleSheetTextField(
            controller: controller.termsController,
            label: 'الشروط والأحكام',
            lines: 5,
          ),
          Obx(
            () => CustomDatePickerField(
              label: 'بداية السريان (اختياري)',
              hint: 'اختر تاريخ ووقت بداية الاتفاقية',
              enableTime: true,
              value: controller.startsAtDate.value == null
                  ? const []
                  : [controller.startsAtDate.value],
              onChanged: (dates) => controller.setAgreementStartDate(
                dates.isEmpty ? null : dates.first,
              ),
            ),
          ),
          AppSpacing.vSm,
          Obx(
            () => CustomDatePickerField(
              label: 'نهاية السريان (اختياري)',
              hint: 'اختر تاريخ ووقت انتهاء الاتفاقية',
              enableTime: true,
              value: controller.endsAtDate.value == null
                  ? const []
                  : [controller.endsAtDate.value],
              onChanged: (dates) => controller.setAgreementEndDate(
                dates.isEmpty ? null : dates.first,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> activate(NetworkPosAgreementEntity agreement) async {
    if (!controller.canManageAgreements) return;
    final confirmed = await CustomDialog.confirmation(
      title: 'اعتماد الاتفاقية',
      message:
          'سيتم اعتماد الإصدار ${agreement.version} كاتفاقية نشطة للعلاقة. لا يمكن تعديل الإصدار بعد اعتماده.',
      confirmLabel: 'اعتماد الاتفاقية',
      onConfirm: () {},
    ).showDialog();
    if (confirmed != true) return;

    await controller.runAgreementAction(
      () => controller.activateUseCase(
        networkPosId: controller.networkPosId,
        agreementId: agreement.agreementId,
      ),
      'تم اعتماد الاتفاقية.',
    );
  }

  Future<void> terminate(NetworkPosAgreementEntity agreement) async {
    if (!controller.canManageAgreements) return;
    final confirmed = await CustomDialog.confirmation(
      title: 'إنهاء الاتفاقية',
      message:
          'سيتم إنهاء الاتفاقية النشطة. لن تُحذف بياناتها أو سجل اعتمادها.',
      confirmLabel: 'إنهاء الاتفاقية',
      onConfirm: () {},
    ).showDialog();
    if (confirmed != true) return;

    await controller.runAgreementAction(
      () => controller.terminateUseCase(
        networkPosId: controller.networkPosId,
        agreementId: agreement.agreementId,
      ),
      'تم إنهاء الاتفاقية.',
    );
  }
}

class _LifecycleSheetTextField extends StatelessWidget {
  const _LifecycleSheetTextField({
    required this.controller,
    required this.label,
    this.required = true,
    this.lines = 1,
  });

  final TextEditingController controller;
  final String label;
  final bool required;
  final int lines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: CustomTextField(
        controller: controller,
        label: label,
        maxLines: lines,
        isRequired: required,
      ),
    );
  }
}
