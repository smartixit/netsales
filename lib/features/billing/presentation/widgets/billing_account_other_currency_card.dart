import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/inputs/custom_dropdown.dart';

class BillingAccountOtherCurrencyCard extends StatelessWidget {
  const BillingAccountOtherCurrencyCard({
    required this.controller,
    super.key,
  });

  final BillingController controller;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Obx(() {
      final availableCurrencies = controller.availableAccountCurrencies;
      if (availableCurrencies.isEmpty) return const SizedBox.shrink();

      return CustomSurfaceCard(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.currency_exchange_rounded,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                AppSpacing.hSm,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'حساب بعملة أخرى',
                        style: AppTypography.titleSmall,
                      ),
                      AppSpacing.vXxs,
                      Text(
                        'ينشأ لكل عملة حساب مستقل، وتبقى أرصدته وحركاته منفصلة.',
                        style: AppTypography.bodySmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            AppSpacing.vMd,
            CustomDropdown<int>(
              items: availableCurrencies
                  .map(
                    (currency) => DropdownItem<int>(
                      value: currency.currencyId,
                      child: Text(currency.code),
                    ),
                  )
                  .toList(growable: false),
              rxValue: controller.selectedCurrencyId,
              onChanged: (value) =>
                  controller.selectedCurrencyId.value = value,
              label: 'عملة الحساب الجديد',
              hint: 'اختر عملة غير مستخدمة',
            ),
            AppSpacing.vSm,
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: CustomButton.outline(
                text: 'إنشاء حساب',
                prefix: Icons.add_business_outlined,
                size: AppButtonSize.small,
                loading: controller.isMutating.value,
                onPressed: controller.selectedCurrencyId.value == null ||
                        controller.isMutating.value
                    ? null
                    : controller.createAccount,
              ),
            ),
          ],
        ),
      );
    });
  }
}
