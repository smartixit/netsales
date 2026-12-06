import 'package:netsales/features/billing/domain/entities/billing_account_entity.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_dialogs.dart';
import 'package:get/get.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_contact_tile.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/inputs/custom_dropdown.dart';

class BillingAccountProfileSection extends StatelessWidget {
  const BillingAccountProfileSection({
    required this.controller,
    required this.account,
    super.key,
  });

  final BillingController controller;
  final BillingAccountEntity account;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 8),
          child: Text('حساب الفوترة', style: AppTypography.titleMedium),
        ),
        CustomSurfaceCard(
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (controller.accounts.length > 1)
                CustomDropdown<int>(
                  items: controller.accounts
                      .map((item) {
                        return DropdownItem<int>(
                          value: item.billingAccountId,
                          child: Text(item.defaultCurrency.code),
                        );
                      })
                      .toList(growable: false),
                  rxValue: controller.selectedAccountId,
                  onChanged: controller.selectAccount,
                  label: 'حساب الفوترة',
                  hint: 'اختر حساب الفوترة',
                ),
              Text(
                account.legalName,
                style: AppTypography.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'رقم الحساب: ${account.accountNumber}',
              ),
              Text('البريد: ${account.billingEmail ?? '—'}'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  CustomButton.outline(
                    text: 'تعديل البيانات',
                    prefix: Icons.edit_outlined,
                    onPressed: () =>
                        BillingDialogs.editAccount(controller, account),
                  ),
                  CustomButton.primary(
                    text: 'إضافة جهة اتصال',
                    prefix: Icons.person_add_alt_1,
                    onPressed: () => BillingDialogs.addContact(controller),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text('جهات الاتصال', style: AppTypography.titleSmall),
              const SizedBox(height: 6),
              if (account.contacts.isEmpty)
                const CustomEmptyState.compact(
                  title: 'لا توجد جهات اتصال مسجلة',
                )
              else
                ...account.contacts.map(
                  (contact) => BillingContactTile(
                    controller: controller,
                    contact: contact,
                  ),
                ),
            ],
          ),
        ),
        Obx(() {
          final availableCurrencies = controller.availableAccountCurrencies;
          if (availableCurrencies.isEmpty) return const SizedBox.shrink();

          return Column(
            children: [
              const SizedBox(height: 12),
              CustomSurfaceCard(
                margin: const EdgeInsets.all(4),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'حساب بعملة أخرى',
                      style: AppTypography.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ينشأ لكل عملة حساب مستقل، وتبقى أرصدته وحركاته منفصلة عن بقية العملات.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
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
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: CustomButton.outline(
                        text: 'إنشاء حساب',
                        prefix: Icons.add_business_outlined,
                        loading: controller.isMutating.value,
                        onPressed:
                            controller.selectedCurrencyId.value == null ||
                                controller.isMutating.value
                            ? null
                            : controller.createAccount,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ],
    );
  }
}
