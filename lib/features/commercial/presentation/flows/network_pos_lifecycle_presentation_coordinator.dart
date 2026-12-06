import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/features/catalog/domain/entities/package_pos_discount_entity.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_agreement_entity.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart';
import 'package:netsales/widgets/dialogs/custom_dialog.dart';
import 'package:netsales/widgets/inputs/custom_dropdown.dart';
import 'package:netsales/widgets/inputs/custom_text_field.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// Owns lifecycle dialogs and form presentation; the controller remains UI-widget agnostic.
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
    controller.discountStartController.text =
        discount?.startDate?.toIso8601String() ?? '';
    controller.discountEndController.text =
        discount?.endDate?.toIso8601String() ?? '';

    Get.dialog<void>(
      CustomDialog(
        type: DialogType.custom,
        title: discount == null ? 'تخصيص خصم للباقة' : 'تعديل خصم نقطة البيع',
        confirmLabel: 'حفظ الخصم',
        cancelLabel: 'إلغاء',
        maxWidth: 620,
        autoCloseOnConfirm: false,
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (discount == null)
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
                )
              else
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'الباقة: ' + controller.packageNameFor(discount.packageId),
                  ),
                ),
              _field(controller.discountCashController, 'نسبة الخصم النقدي %'),
              _field(controller.discountCreditController, 'نسبة الخصم الآجل %'),
              _field(
                controller.discountStartController,
                'بداية السريان (اختياري)',
                required: false,
              ),
              _field(
                controller.discountEndController,
                'نهاية السريان (اختياري)',
                required: false,
              ),
            ],
          ),
        ),
        onConfirm: () => controller.saveDiscount(discount: discount),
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
    controller.startsAtController.text = agreement?.startsAt ?? '';
    controller.endsAtController.text = agreement?.endsAt ?? '';

    Get.dialog<void>(
      CustomDialog(
        type: DialogType.custom,
        title: agreement == null
            ? 'إنشاء مسودة اتفاقية'
            : 'تعديل مسودة الاتفاقية',
        confirmLabel: 'حفظ المسودة',
        cancelLabel: 'إلغاء',
        maxWidth: 640,
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(controller.titleController, 'عنوان الاتفاقية'),
              _field(controller.referenceController, 'المرجع', required: false),
              _field(controller.termsController, 'الشروط والأحكام', lines: 5),
              _field(
                controller.startsAtController,
                'بداية السريان (YYYY-MM-DD HH:mm:ss)',
                required: false,
              ),
              _field(
                controller.endsAtController,
                'نهاية السريان (YYYY-MM-DD HH:mm:ss)',
                required: false,
              ),
            ],
          ),
        ),
        autoCloseOnConfirm: false,
        onConfirm: () => controller.saveDraft(agreement: agreement),
      ),
    );
  }

  Future<void> activate(NetworkPosAgreementEntity agreement) async {
    if (!controller.canManageAgreements) return;
    final confirmed = await CustomDialog.confirmation(
      title: 'اعتماد الاتفاقية',
      message:
          'سيتم اعتماد الإصدار ' +
          agreement.version.toString() +
          ' كاتفاقية نشطة للعلاقة. لا يمكن تعديل الإصدار بعد اعتماده.',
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

  Widget _field(
    TextEditingController fieldController,
    String label, {
    bool required = true,
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: CustomTextField(
      controller: fieldController,
      label: label,
      maxLines: lines,
      isRequired: required,
    ),
  );
}
