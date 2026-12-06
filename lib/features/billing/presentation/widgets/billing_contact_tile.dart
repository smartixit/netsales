import 'package:flutter/material.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_contact_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_contact_input_entity.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_dialogs.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_info_list_tile.dart';

class BillingContactTile extends StatelessWidget {
  const BillingContactTile({
    required this.controller,
    required this.contact,
    super.key,
  });

  final BillingController controller;
  final BillingAccountContactEntity contact;

  @override
  Widget build(BuildContext context) {
    final details = [
      contact.email,
      contact.phone,
      if (contact.isPrimary) 'أساسية',
      if (contact.receivesInvoices) 'تستقبل الفواتير',
    ].where((value) => value != null && value.toString().isNotEmpty).join(' • ');

    return CustomInfoListTile(
      padding: EdgeInsets.zero,
      title: Text(contact.name),
      subtitle: Text(details),
      trailing: Wrap(
        children: [
          if (!contact.isPrimary)
            CustomButton.text(
              text: 'تعيين أساسية',
              onPressed: () => controller.updateContact(
                contact.contactId,
                BillingAccountContactInputEntity(
                  name: contact.name,
                  email: contact.email,
                  phone: contact.phone,
                  isPrimary: true,
                  receivesInvoices: contact.receivesInvoices,
                ),
              ),
            ),
          CustomButton.text(
            text: 'تعديل',
            onPressed: () => BillingDialogs.editContact(controller, contact),
          ),
          CustomButton.text(
            text: 'حذف',
            foregroundColor: Theme.of(context).colorScheme.error,
            onPressed: () =>
                BillingDialogs.deleteContact(controller, contact.contactId),
          ),
        ],
      ),
    );
  }
}
