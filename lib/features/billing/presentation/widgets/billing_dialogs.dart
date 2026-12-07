import 'package:flutter/material.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/enums/billing_status.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/enums/billing_subscription_event_type.dart';
import 'package:netsales/core/enums/billing_trial_duration_unit.dart';
import 'package:get/get.dart';
import 'package:netsales/core/services/file_picker_service.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_contact_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_contact_input_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_update_entity.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/domain/entities/billing_amount_parser.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_trial_policy_summary.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/cards/custom_info_list_tile.dart';
import 'package:netsales/widgets/indicators/custom_interactive_amount_text.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_invoice_details_content.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_status_badge.dart';
import 'package:netsales/widgets/dialogs/custom_dialog.dart';
import 'package:netsales/widgets/inputs/custom_dropdown.dart';
import 'package:netsales/widgets/inputs/custom_amount_field.dart';
import 'package:netsales/widgets/inputs/custom_text_field.dart';
import 'package:netsales/widgets/pickers/custom_file_picker.dart';
import 'package:netsales/widgets/lists/custom_cursor_load_more.dart';
import 'package:netsales/widgets/document_details/custom_document_timeline.dart';

/// تدفقات حوارات الفوترة المعتمدة. جميع النوافذ تمر عبر CustomDialog،
/// ومدخلات الملفات تمر عبر CustomFilePicker وخدمة الملفات المركزية.
class BillingDialogs {
  BillingDialogs._();

  static Future<void> editAccount(
    BillingController controller,
    BillingAccountEntity account,
  ) async {
    final legal = TextEditingController(text: account.legalName);
    final email = TextEditingController(text: account.billingEmail ?? '');
    final tax = TextEditingController(text: account.taxNumber ?? '');
    final address = TextEditingController(text: account.billingAddress ?? '');
    final terms = TextEditingController(
      text: account.paymentTermsDays.toString(),
    );
    try {
      final accepted = await CustomDialog.show(
        type: DialogType.custom,
        title: 'تعديل حساب الفوترة',
        maxWidth: 560,
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                controller: legal,
                label: 'الاسم القانوني',
                isRequired: true,
              ),
              CustomTextField(
                controller: email,
                label: 'البريد المحاسبي',
                keyboardType: TextInputType.emailAddress,
                isRequired: false,
              ),
              CustomTextField(
                controller: tax,
                label: 'الرقم الضريبي',
                isRequired: false,
              ),
              CustomTextField(
                controller: address,
                label: 'عنوان الفوترة',
                maxLines: 2,
                isRequired: false,
              ),
              CustomTextField(
                controller: terms,
                label: 'أيام السداد',
                keyboardType: TextInputType.number,
                isRequired: true,
              ),
            ],
          ),
        ),
        confirmLabel: 'حفظ',
        cancelLabel: 'إلغاء',
      );
      if (accepted == true && legal.text.trim().isNotEmpty) {
        await controller.updateAccount(
          BillingAccountUpdateEntity(
            legalName: legal.text.trim(),
            billingEmail: email.text.trim().isEmpty
                ? null
                : email.text.trim(),
            taxNumber: tax.text.trim().isEmpty ? null : tax.text.trim(),
            billingAddress: address.text.trim().isEmpty
                ? null
                : address.text.trim(),
            paymentTermsDays: int.tryParse(terms.text.trim()) ?? 0,
          ),
        );
      }
    } finally {
      legal.dispose();
      email.dispose();
      tax.dispose();
      address.dispose();
      terms.dispose();
    }
  }

  static Future<void> addContact(BillingController controller) async {
    final name = TextEditingController();
    final email = TextEditingController();
    final phone = TextEditingController();
    try {
      final accepted = await CustomDialog.show(
        type: DialogType.custom,
        title: 'إضافة جهة اتصال',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(controller: name, label: 'الاسم', isRequired: true),
            CustomTextField(
              controller: email,
              label: 'البريد الإلكتروني',
              keyboardType: TextInputType.emailAddress,
              isRequired: false,
            ),
            CustomTextField(
              controller: phone,
              label: 'رقم الهاتف',
              keyboardType: TextInputType.phone,
              isRequired: false,
            ),
          ],
        ),
        confirmLabel: 'إضافة',
        cancelLabel: 'إلغاء',
      );
      if (accepted == true && name.text.trim().isNotEmpty) {
        await controller.createContact(
          BillingAccountContactInputEntity(
            name: name.text.trim(),
            email: email.text.trim().isEmpty ? null : email.text.trim(),
            phone: phone.text.trim().isEmpty ? null : phone.text.trim(),
            isPrimary: false,
            receivesInvoices: true,
          ),
        );
      }
    } finally {
      name.dispose();
      email.dispose();
      phone.dispose();
    }
  }

  static Future<void> editContact(
    BillingController controller,
    BillingAccountContactEntity contact,
  ) async {
    final name = TextEditingController(text: contact.name);
    final email = TextEditingController(text: contact.email ?? '');
    final phone = TextEditingController(text: contact.phone ?? '');
    try {
      final accepted = await CustomDialog.show(
        type: DialogType.custom,
        title: 'تعديل جهة الاتصال',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(controller: name, label: 'الاسم', isRequired: true),
            CustomTextField(
              controller: email,
              label: 'البريد الإلكتروني',
              keyboardType: TextInputType.emailAddress,
              isRequired: false,
            ),
            CustomTextField(
              controller: phone,
              label: 'رقم الهاتف',
              keyboardType: TextInputType.phone,
              isRequired: false,
            ),
          ],
        ),
        confirmLabel: 'حفظ',
        cancelLabel: 'إلغاء',
      );
      if (accepted == true && name.text.trim().isNotEmpty) {
        await controller.updateContact(
          contact.contactId,
          BillingAccountContactInputEntity(
            name: name.text.trim(),
            email: email.text.trim().isEmpty ? null : email.text.trim(),
            phone: phone.text.trim().isEmpty ? null : phone.text.trim(),
          ),
        );
      }
    } finally {
      name.dispose();
      email.dispose();
      phone.dispose();
    }
  }

  static Future<void> deleteContact(
    BillingController controller,
    int id,
  ) async {
    final accepted = await CustomDialog.show(
      type: DialogType.danger,
      title: 'حذف جهة الاتصال',
      message: 'هل تريد حذف جهة الاتصال المحددة؟',
      confirmLabel: 'حذف',
      cancelLabel: 'إلغاء',
    );
    if (accepted == true) await controller.deleteContact(id);
  }

  static Future<void> invoiceDetails(
    BillingController controller,
    int invoiceId,
  ) async {
    await controller.loadInvoiceDetails(invoiceId);
    final invoice = controller.invoiceDetails.value;
    if (invoice == null) {
      await CustomDialog.show(
        type: DialogType.error,
        title: 'تعذر تحميل تفاصيل الفاتورة',
        message: controller.invoiceDetailsError.value ??
            'لم يتمكن الخادم من إرجاع بيانات الفاتورة.',
        confirmLabel: 'حسناً',
      );
      return;
    }

    await CustomDialog.show(
      type: DialogType.info,
      title: 'تفاصيل الفاتورة',
      confirmLabel: 'إغلاق',
      maxWidth: 680,
      content: SingleChildScrollView(
        child: BillingInvoiceDetailsContent(invoice: invoice),
      ),
    );
  }

  static Future<void> payInvoice(
    BillingController controller,
    Map<String, dynamic> invoice,
  ) async {
    final invoiceId = (invoice['invoice_id'] as num?)?.toInt();
    final availableMinor =
        int.tryParse(invoice['available_to_submit_minor']?.toString() ?? '0') ??
        0;
    final availableAmount = invoice['available_to_submit']?.toString() ?? '';
    final rawCurrency = invoice['currency'];
    final currency = rawCurrency is Map
        ? Map<String, dynamic>.from(rawCurrency)
        : const <String, dynamic>{};
    final currencyCode = currency['code']?.toString() ?? '';
    final decimalPlaces = (currency['decimal_places'] as num?)?.toInt() ?? 2;

    if (invoiceId == null ||
        invoice['can_submit_payment'] != true ||
        availableMinor <= 0) {
      return;
    }
    if (controller.paymentMethods.isEmpty) {
      await CustomDialog.show(
        type: DialogType.warning,
        title: 'لا تتوفر وسيلة دفع',
        message: 'لا توجد وسيلة دفع نشطة متاحة بعملة هذه الفاتورة حالياً.',
        confirmLabel: 'حسناً',
      );
      return;
    }

    final amount = TextEditingController(text: availableAmount);
    final reference = TextEditingController();
    controller.paymentProof.value = null;
    try {
      final accepted = await CustomDialog.show(
        type: DialogType.custom,
        title: 'تسجيل دفعة على الفاتورة',
        maxWidth: 560,
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'المتاح لتسجيل طلب دفع: $availableAmount $currencyCode',
                ),
              ),
              const SizedBox(height: 10),
              Obx(
                () => CustomDropdown<int>(
                  items: controller.paymentMethods
                      .map(
                        (method) => DropdownItem<int>(
                          value: (method['payment_method_id'] as num).toInt(),
                          child: Text(
                            method['name']?.toString() ??
                                method['method_key']?.toString() ??
                                'وسيلة دفع',
                          ),
                        ),
                      )
                      .toList(),
                  rxValue: controller.selectedPaymentMethodId,
                  onChanged: (id) {
                    if (id != controller.selectedPaymentMethodId.value) {
                      controller.paymentProof.value = null;
                    }
                    controller.selectedPaymentMethodId.value = id;
                  },
                  label: 'وسيلة الدفع',
                  hint: 'اختر وسيلة الدفع',
                ),
              ),
              CustomAmountField(
                controller: amount,
                label: 'المبلغ ($currencyCode)',
                decimalPlaces: decimalPlaces,
                showCurrency: false,
              ),
              CustomTextField(
                controller: reference,
                label: 'مرجع التحويل',
                isRequired: false,
              ),
              const SizedBox(height: 8),
              Obx(() {
                final selectedId = controller.selectedPaymentMethodId.value;
                final selectedMethod = controller.paymentMethods.firstWhereOrNull(
                  (method) =>
                      (method['payment_method_id'] as num?)?.toInt() ==
                      selectedId,
                );
                final requiresProof = selectedMethod?['requires_proof'] == true;
                final rawInstructions =
                    selectedMethod?['instructions']?.toString().trim();
                final instructions = rawInstructions == null ||
                        rawInstructions.isEmpty
                    ? null
                    : rawInstructions;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (instructions != null) ...[
                      CustomSurfaceCard(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'تعليمات وسيلة الدفع',
                              style: AppTypography.titleSmall,
                            ),
                            const SizedBox(height: 6),
                            Text(instructions),
                          ],
                        ),
                      ),
                    ],
                    if (requiresProof)
                      CustomFilePicker.single(
                        key: ValueKey(selectedId),
                        initialFile: controller.paymentProof.value,
                        onFileChanged: (file) =>
                            controller.paymentProof.value = file,
                        preset: FileTypePreset.custom,
                        allowedExtensions: const [
                          'pdf',
                          'jpg',
                          'jpeg',
                          'png',
                          'webp',
                        ],
                        maxFileSizeBytes: 8 * 1024 * 1024,
                        label: 'إثبات الدفع (مطلوب)',
                        hint: 'PDF أو JPG أو PNG أو WEBP، بحد أقصى 8MB',
                        displayMode: FilePickerDisplayMode.button,
                      ),
                  ],
                );
              }),
              const SizedBox(height: 8),
              const Text(
                'يُسجل الطلب للمراجعة أولاً. لا يُعد المبلغ مدفوعاً ولا تتفعل الاستحقاقات المرتبطة به قبل اعتماد المنصة.',
              ),
            ],
          ),
        ),
        confirmLabel: 'إرسال طلب الدفع',
        cancelLabel: 'إلغاء',
      );

      final amountMinor = BillingAmountParser.toMinor(
        amount.text,
        decimalPlaces,
      );
      final methodId = controller.selectedPaymentMethodId.value;
      final selectedMethod = controller.paymentMethods.firstWhereOrNull(
        (method) =>
            (method['payment_method_id'] as num?)?.toInt() == methodId,
      );
      final requiresProof = selectedMethod?['requires_proof'] == true;
      final proofPath = controller.paymentProof.value?.path;

      if (accepted != true) return;
      if (amountMinor == null || amountMinor > availableMinor) {
        await CustomDialog.show(
          type: DialogType.error,
          title: 'قيمة الدفعة غير صالحة',
          message:
              'أدخل مبلغاً موجباً بدقة لا تتجاوز $decimalPlaces منازل عشرية، وألا يتجاوز الرصيد المتاح $availableAmount $currencyCode.',
          confirmLabel: 'حسناً',
        );
        return;
      }
      if (methodId == null || selectedMethod == null) {
        await CustomDialog.show(
          type: DialogType.error,
          title: 'وسيلة الدفع مطلوبة',
          message: 'اختر وسيلة الدفع التي تم استخدامها قبل إرسال طلب الدفع.',
          confirmLabel: 'حسناً',
        );
        return;
      }
      if (requiresProof && (proofPath == null || proofPath.isEmpty)) {
        await CustomDialog.show(
          type: DialogType.error,
          title: 'إثبات الدفع مطلوب',
          message: 'وسيلة الدفع المختارة تشترط إرفاق إثبات قبل إرسال الطلب.',
          confirmLabel: 'حسناً',
        );
        return;
      }

      await controller.recordPayment(
        invoiceId,
        methodId,
        amountMinor,
        reference.text.trim().isEmpty ? null : reference.text.trim(),
        requiresProof ? proofPath : null,
      );
    } finally {
      controller.paymentProof.value = null;
      amount.dispose();
      reference.dispose();
    }
  }

  static Future<void> subscriptionDetails(
    BillingController controller,
    int id,
  ) async {
    await controller.loadSubscriptionDetails(id);
    final detail = controller.subscriptionDetails.value;
    if (detail == null) {
      await CustomDialog.show(
        type: DialogType.error,
        title: 'تعذر تحميل تفاصيل الاشتراك',
        message:
            controller.errorMessage.value ??
            'لم يتمكن الخادم من إرجاع تفاصيل الاشتراك.',
        confirmLabel: 'حسناً',
      );
      return;
    }
    final rawRedemption = detail['trial_redemption'];
    final redemption = rawRedemption is Map
        ? Map<String, dynamic>.from(rawRedemption)
        : null;
    final rawPolicy = detail['trial_policy_snapshot'];
    final policy = rawPolicy is Map
        ? Map<String, dynamic>.from(rawPolicy)
        : <String, dynamic>{};
    final rawPolicyVersion = redemption?['policy_version'];
    final policyVersion = rawPolicyVersion is Map
        ? Map<String, dynamic>.from(rawPolicyVersion)
        : <String, dynamic>{};
    final rawEntitlementConfig = policy['entitlement_config'];
    final entitlementConfig = rawEntitlementConfig is Map
        ? Map<String, dynamic>.from(rawEntitlementConfig)
        : <String, dynamic>{};
    final trial = redemption == null && policy.isEmpty
        ? null
        : <String, dynamic>{
            'status': redemption?['status'],
            'redemption_scope':
                redemption?['redemption_scope'] ?? policy['redemption_scope'],
            'start': detail['trial_start'],
            'end': detail['trial_end'],
            'start_at': detail['trial_start_at'],
            'end_at': detail['trial_end_at'],
            'server_now': detail['server_now'],
            'duration_value':
                policy['duration_value'] ?? policyVersion['duration_value'],
            'duration_unit':
                policy['duration_unit'] ?? policyVersion['duration_unit'],
            'start_trigger':
                policy['start_trigger'] ?? policyVersion['start_trigger'],
            'eligibility_mode':
                policy['eligibility_mode'] ?? policyVersion['eligibility_mode'],
            'requires_manual_approval':
                policy['requires_manual_approval'] ??
                policyVersion['requires_manual_approval'] ??
                false,
            'end_behavior':
                policy['end_behavior'] ?? policyVersion['end_behavior'],
            'entitlement_mode':
                policy['entitlement_mode'] ??
                policyVersion['entitlement_mode'] ??
                'FULL_PLAN',
            'allowed_features':
                entitlementConfig['allowed_features'] ?? const <dynamic>[],
            'awaiting_first_activation':
                detail['status'] == 'INCOMPLETE' &&
                (policy['start_trigger'] ?? policyVersion['start_trigger']) ==
                    'FIRST_ACTIVATION',
            'adjustments': redemption?['adjustments'] ?? const <dynamic>[],
          };
    await CustomDialog.show(
      type: DialogType.info,
      title: 'تفاصيل الاشتراك',
      confirmLabel: 'إغلاق',
      maxWidth: 600,
      content: Obx(
        () => SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'الحالة: ${detail['status_label']?.toString() ?? detail['status']?.toString() ?? '—'}',
              ),
              Text(
                'بداية الفترة: ${detail['current_period_start']?.toString() ?? '—'}',
              ),
              Text(
                'نهاية الفترة: ${detail['current_period_end']?.toString() ?? '—'}',
              ),
              if (trial != null) ...[
                const SizedBox(height: 8),
                BillingTrialPolicySummary(trial: trial),
              ],
              const SizedBox(height: 10),
              Text('فواتير الاشتراك', style: AppTypography.titleSmall),
              if (controller.subscriptionInvoices.isEmpty)
                const Padding(
                  padding: EdgeInsetsDirectional.only(top: 8),
                  child: Text('لا توجد فواتير مرتبطة بهذا الاشتراك.'),
                )
              else
                ...controller.subscriptionInvoices.map((invoice) {
                  final rawCurrency = invoice['currency'];
                  final currency = rawCurrency is Map
                      ? Map<String, dynamic>.from(rawCurrency)
                      : const <String, dynamic>{};
                  final currencyCode = currency['code']?.toString();
                  final decimalPlaces =
                      (currency['decimal_places'] as num?)?.toInt() ?? 2;

                  return CustomSurfaceCard(
                    margin: const EdgeInsetsDirectional.only(top: 8),
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                invoice['invoice_number']?.toString() ??
                                    'فاتورة',
                                style: AppTypography.titleSmall,
                              ),
                              const SizedBox(height: 5),
                              BillingStatusBadge(
                                status: invoice['status']?.toString(),
                                serverLabel:
                                    invoice['status_label']?.toString(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('المتبقي', style: AppTypography.labelSmall),
                            CustomInteractiveAmountText(
                              amount: invoice['remaining'] ?? '—',
                              currencyCode: currencyCode,
                              decimalPlaces: decimalPlaces,
                              enableTooltip: false,
                              trailingText: currencyCode,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              const SizedBox(height: 10),
              const SizedBox(height: 10),
              Text('الاستخدام المسجل', style: AppTypography.titleSmall),
              if (controller.usageRows.isEmpty)
                const Padding(
                  padding: EdgeInsetsDirectional.only(top: 8),
                  child: Text('لا توجد سجلات استخدام ضمن هذه الفترة.'),
                )
              else
                ...controller.usageRows.map((row) {
                  final rawMeter = row['meter'];
                  final meter = rawMeter is Map
                      ? Map<String, dynamic>.from(rawMeter)
                      : const <String, dynamic>{};
                  final periodStart = row['period_start']?.toString();
                  final periodEnd = row['period_end']?.toString();
                  final periodLabel = periodStart == null && periodEnd == null
                      ? null
                      : '${periodStart ?? '—'} – ${periodEnd ?? '—'}';
                  final unit = meter['unit']?.toString().trim();
                  final quantity = row['quantity']?.toString() ?? '0';

                  return CustomInfoListTile(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    title: Text(
                      meter['name']?.toString() ??
                          row['meter_key']?.toString() ??
                          'عداد استخدام',
                    ),
                    subtitle: periodLabel == null
                        ? null
                        : Text('الفترة: $periodLabel'),
                    trailing: Text(
                      [
                        quantity,
                        if (unit != null && unit.isNotEmpty) unit,
                      ].join(' '),
                      style: AppTypography.titleSmall,
                    ),
                  );
                }),
              CustomCursorLoadMore(
                hasMore: controller.usagePage.hasMore,
                isLoading: controller.usagePage.isLoadingMore.value,
                error: controller.usagePage.loadMoreError.value,
                onPressed: controller.loadMoreUsage,
                label: 'تحميل المزيد من سجلات الاستخدام',
              ),
              const SizedBox(height: 16),
              CustomDocumentTimeline(
                title: 'تاريخ الاشتراك والأحداث',
                nodes: List.generate(controller.chronologicalEventRows.length, (index) {
                  final event = controller.chronologicalEventRows[index];
                  final eventType =
                      event['event_type']?.toString() ?? '';
                  final eventKind =
                      BillingSubscriptionEventType.fromWire(eventType);
                  final fromStatus =
                      event['from_status']?.toString().trim();
                  final toStatus = event['to_status']?.toString().trim();
                  final fromStatusLabel =
                      fromStatus == null || fromStatus.isEmpty
                      ? null
                      : EnumPresentationRegistry.resolveBillingStatus(
                          BillingStatus.fromWire(fromStatus),
                        ).label;
                  final toStatusLabel =
                      toStatus == null || toStatus.isEmpty
                      ? null
                      : EnumPresentationRegistry.resolveBillingStatus(
                          BillingStatus.fromWire(toStatus),
                        ).label;
                  final transition = [
                    ?fromStatusLabel,
                    ?toStatusLabel,
                  ].join('  ←  ');
                  final isCancellation =
                      eventKind == BillingSubscriptionEventType.cancellationScheduled ||
                      eventKind == BillingSubscriptionEventType.subscriptionCanceled ||
                      eventKind ==
                          BillingSubscriptionEventType.subscriptionCanceledAtPeriodEnd;
                  final isActivation = toStatus == 'ACTIVE' ||
                      toStatus == 'TRIALING';

                  return DocumentTimelineNodeData(
                    title: EnumPresentationRegistry.resolveBillingSubscriptionEventType(
                      eventKind,
                      rawValue: eventType,
                    ).label,
                    subtitle: transition,
                    timestamp: event['occurred_at']?.toString(),
                    icon: isCancellation
                        ? Icons.event_busy_outlined
                        : isActivation
                            ? Icons.verified_outlined
                            : Icons.history_rounded,
                    isCompleted: true,
                    isLast: index == controller.chronologicalEventRows.length - 1,
                  );
                }),
              ),
              if (controller.eventRows.isEmpty)
                const Padding(
                  padding: EdgeInsetsDirectional.only(top: 8),
                  child: Text('لا توجد أحداث مسجلة لهذا الاشتراك بعد.'),
                ),
              CustomCursorLoadMore(
                hasMore: controller.eventsPage.hasMore,
                isLoading: controller.eventsPage.isLoadingMore.value,
                error: controller.eventsPage.loadMoreError.value,
                onPressed: controller.loadMoreEvents,
                label: 'تحميل المزيد من الأحداث',
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Future<void> purchase(
    BillingController controller,
    int priceId,
  ) async {
    final eligibility = await controller.checkTrial(priceId);
    if (eligibility == null) return;
    final ready = eligibility.purchaseReady;
    final trialEligible = eligibility.trialEligible;
    final trialPolicy = eligibility.trial;
    final blockers = eligibility.blockers
        .map(_purchaseBlockerLabel)
        .join('، ');
    final accepted = await CustomDialog.show(
      type: ready ? DialogType.confirmation : DialogType.warning,
      title: 'تأكيد الاشتراك',
      message: !ready
          ? 'لا يمكن الشراء حالياً: $blockers'
          : '${trialEligible ? 'أهلية التجربة متاحة وفق سياسة المنصة المبينة أدناه.' : 'لا توجد أهلية لتجربة مجانية لهذا السعر؛ سيتم الشراء وفق السعر والدورة المنشورين.'} لن تُفعّل الاستحقاقات المدفوعة قبل اعتماد الدفع.',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!trialEligible && eligibility.reasonCode != null)
            Text(
              'سبب عدم الأهلية: ${_trialReasonLabel(eligibility.reasonCode!)}',
            ),
          if (trialPolicy != null)
            CustomSurfaceCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('شروط التجربة لهذا السعر', style: AppTypography.titleSmall),
                  const SizedBox(height: 8),
                  CustomStatusBadge.fromPresentation(
                    EnumPresentationRegistry.resolveBillingTrialEntitlementMode(
                      trialPolicy.entitlementMode,
                    ),
                  ),
                  if (trialPolicy.durationValue != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'مدة التجربة: ${trialPolicy.durationValue} ${switch (trialPolicy.durationUnit) {
                        BillingTrialDurationUnit.hour => 'ساعة',
                        BillingTrialDurationUnit.day => 'يوم',
                        BillingTrialDurationUnit.week => 'أسبوع',
                        BillingTrialDurationUnit.month => 'شهر',
                        BillingTrialDurationUnit.unknown => 'غير محددة',
                      }}',
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
      confirmLabel: ready ? 'متابعة' : 'فهمت',
      cancelLabel: 'رجوع',
    );
    if (accepted == true && ready) await controller.purchase(priceId);
  }

  static String _trialReasonLabel(String code) => switch (code) {
    'TRIAL_NOT_AVAILABLE' => 'لا توجد سياسة تجربة منشورة لهذا السعر',
    'TRIAL_ALREADY_REDEEMED' => 'تم استخدام التجربة مسبقاً ضمن نطاق السياسة',
    _ => code,
  };

  static String _purchaseBlockerLabel(String code) => switch (code) {
    'DUNNING_POLICY_UNAVAILABLE' => 'سياسة التحصيل غير منشورة أو غير فعالة',
    'NETWORK_SUBSCRIPTION_ALREADY_EXISTS' => 'توجد دورة اشتراك قائمة للشبكة',
    _ => code,
  };

  static Future<void> cancelSubscription(
    BillingController controller,
    int id, {
    bool allowPeriodEnd = true,
    bool alreadyScheduled = false,
  }) async {
    final accepted = await CustomDialog.show(
      type: DialogType.danger,
      title: alreadyScheduled ? 'إنهاء الاشتراك الآن' : 'إلغاء الاشتراك',
      message: alreadyScheduled
          ? 'الإلغاء مجدول بالفعل عند نهاية الفترة الحالية. تأكيد هذا الإجراء ينهي الاشتراك الآن وفق سياسة الخادم.'
          : allowPeriodEnd
              ? 'اختر توقيت الإلغاء. الإلغاء الفوري ينهي الاستحقاقات وفق سياسة الخادم ولا يمكن التراجع عنه من هذه الشاشة.'
              : 'هذه الحالة لا تسمح بجدولة الإلغاء لنهاية الفترة. سيؤدي التأكيد إلى الإلغاء الفوري وإنهاء الاستحقاقات وفق سياسة الخادم.',
      confirmLabel: alreadyScheduled ? 'إنهاء الآن' : 'إلغاء فوري',
      cancelLabel: 'رجوع',
      secondaryActionLabel: allowPeriodEnd ? 'نهاية الفترة' : null,
      onConfirm: () => controller.cancel(id, atPeriodEnd: false),
      onSecondaryAction: allowPeriodEnd
          ? () {
              Get.back(result: true);
              controller.cancel(id, atPeriodEnd: true);
            }
          : null,
    );
    // إجراء الإلغاء الفوري يتم في onConfirm بعد إغلاق الحوار.
    if (accepted == true) return;
  }
}
