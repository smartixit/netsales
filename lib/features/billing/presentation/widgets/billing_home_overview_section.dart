import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_dialogs.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_resource_quota_indicator.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_info_list_tile.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/dividers/custom_divider.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';
import 'package:netsales/widgets/indicators/custom_interactive_amount_text.dart';

/// Composition-only overview of the selected network billing account.
class BillingHomeOverviewSection extends StatelessWidget {
  const BillingHomeOverviewSection({
    required this.controller,
    required this.account,
    super.key,
  });

  final BillingController controller;
  final Map<String, dynamic> account;

  @override
  Widget build(BuildContext context) {
    final rawAccountCurrency = account['default_currency'];
    final accountCurrency = rawAccountCurrency is Map
        ? Map<String, dynamic>.from(rawAccountCurrency)
        : const <String, dynamic>{};
    final accountCurrencyCode = accountCurrency['code']?.toString() ?? '—';

    return Obx(() {
      final subscription = controller.currentSubscription;
      final rawPlan = subscription?['plan'];
      final plan = rawPlan is Map
          ? Map<String, dynamic>.from(rawPlan)
          : const <String, dynamic>{};
      final invoice = controller.outstandingInvoice;
      final rawInvoiceCurrency = invoice?['currency'];
      final invoiceCurrency = rawInvoiceCurrency is Map
          ? Map<String, dynamic>.from(rawInvoiceCurrency)
          : const <String, dynamic>{};
      final invoiceCurrencyCode =
          invoiceCurrency['code']?.toString() ?? accountCurrencyCode;
      final invoiceDecimalPlaces =
          (invoiceCurrency['decimal_places'] as num?)?.toInt() ?? 2;
      final availableMinor = invoice == null
          ? 0
          : int.tryParse(
                  invoice['available_to_submit_minor']?.toString() ?? '0',
                ) ??
                0;
      final canSubmitPayment =
          invoice?['can_submit_payment'] == true && availableMinor > 0;
      final pendingPaymentMinor = invoice == null
          ? 0
          : int.tryParse(invoice['pending_payment_minor']?.toString() ?? '0') ??
                0;
      final quotaFeatures = controller.resourceQuotaFeatures;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomSurfaceCard(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('حساب الفوترة', style: AppTypography.labelMedium),
                const SizedBox(height: 5),
                Text(
                  account['legal_name']?.toString() ?? 'حساب الشبكة',
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 8),
                BillingStatusBadge(status: account['status']?.toString()),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 24,
                  runSpacing: 10,
                  children: [
                    _BillingAccountFact(
                      label: 'رقم الحساب',
                      value: account['account_number']?.toString() ?? '—',
                    ),
                    _BillingAccountFact(
                      label: 'العملة',
                      value: accountCurrencyCode,
                    ),
                    _BillingAccountFact(
                      label: 'شروط السداد',
                      value:
                          '${account['payment_terms_days']?.toString() ?? '0'} يوم',
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 18, 4, 8),
            child: Text('الاشتراك الحالي', style: AppTypography.titleMedium),
          ),
          if (subscription == null)
            const CustomSurfaceCard(
              margin: EdgeInsets.all(4),
              padding: EdgeInsets.all(14),
              child: CustomEmptyState.compact(
                title: 'لا يوجد اشتراك حالي',
                subtitle: 'اختر خطة منشورة لبدء دورة الاشتراك.',
              ),
            )
          else
            CustomSurfaceCard(
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plan['name']?.toString() ?? 'اشتراك NetSales',
                              style: AppTypography.titleLarge,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'نهاية الفترة: ${subscription['current_period_end']?.toString() ?? '—'}',
                              style: AppTypography.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      BillingStatusBadge(
                        status: subscription['status']?.toString(),
                        serverLabel: subscription['status_label']?.toString(),
                      ),
                    ],
                  ),
                  if (subscription['trial_end'] != null) ...[
                    const SizedBox(height: 8),
                    _BillingAccountFact(
                      label: 'نهاية التجربة',
                      value: subscription['trial_end'].toString(),
                    ),
                  ],
                  if (subscription['grace_period_ends_at'] != null) ...[
                    const SizedBox(height: 8),
                    _BillingAccountFact(
                      label: 'نهاية مهلة السماح',
                      value: subscription['grace_period_ends_at'].toString(),
                    ),
                  ],
                  if (subscription['cancel_at_period_end'] == true) ...[
                    const SizedBox(height: 10),
                    Text(
                      'الإلغاء مجدول عند نهاية الفترة الحالية.',
                      style: AppTypography.bodySmall.copyWith(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: CustomButton.text(
                      text: 'عرض دورة الاشتراك',
                      suffix: Icons.arrow_forward_rounded,
                      onPressed: () => controller.selectWorkspaceTab(1),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 18, 4, 8),
            child: Text('الفاتورة المستحقة', style: AppTypography.titleMedium),
          ),
          if (invoice == null)
            const CustomSurfaceCard(
              margin: EdgeInsets.all(4),
              padding: EdgeInsets.all(14),
              child: CustomEmptyState.compact(
                title: 'لا توجد ذمم مفتوحة',
                subtitle: 'لا توجد فاتورة مستحقة على حساب الفوترة حالياً.',
              ),
            )
          else
            CustomSurfaceCard(
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              invoice['invoice_number']?.toString() ?? 'فاتورة',
                              style: AppTypography.titleSmall,
                            ),
                            const SizedBox(height: 5),
                            BillingStatusBadge(
                              status: invoice['status']?.toString(),
                              serverLabel: invoice['status_label']?.toString(),
                            ),
                            if (invoice['due_on'] != null)
                              Text(
                                'تاريخ الاستحقاق: ${invoice['due_on']}',
                                style: AppTypography.bodySmall,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('الرصيد المتبقي', style: AppTypography.labelSmall),
                          CustomInteractiveAmountText(
                            amount: invoice['remaining'] ?? '—',
                            currencyCode: invoiceCurrencyCode,
                            decimalPlaces: invoiceDecimalPlaces,
                            enableTooltip: false,
                            trailingText: invoiceCurrencyCode,
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (pendingPaymentMinor > 0) ...[
                    const CustomDivider(extent: 1),
                    CustomInfoListTile(
                      padding: EdgeInsets.zero,
                      title: const Text('طلبات دفع قيد المراجعة'),
                      subtitle: const Text(
                        'هذه الطلبات محجوزة للمراجعة ولا تُحسب كمدفوعات معتمدة.',
                      ),
                      trailing: CustomInteractiveAmountText(
                        amount: invoice['pending_payment'] ?? '—',
                        currencyCode: invoiceCurrencyCode,
                        decimalPlaces: invoiceDecimalPlaces,
                        enableTooltip: false,
                        trailingText: invoiceCurrencyCode,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      CustomButton.text(
                        text: 'تفاصيل الفاتورة',
                        onPressed: (invoice['invoice_id'] as num?) == null
                            ? null
                            : () => BillingDialogs.invoiceDetails(
                                controller,
                                (invoice['invoice_id'] as num).toInt(),
                              ),
                      ),
                      if (canSubmitPayment &&
                          controller.paymentMethods.isNotEmpty)
                        CustomButton.primary(
                          text: 'تقديم طلب دفع',
                          loading: controller.isMutating.value,
                          onPressed: controller.isMutating.value
                              ? null
                              : () => BillingDialogs.payInvoice(
                                  controller,
                                  invoice,
                                ),
                        )
                      else if (canSubmitPayment)
                        const Text('لا توجد وسيلة دفع متاحة بهذه العملة.'),
                    ],
                  ),
                ],
              ),
            ),
          if (quotaFeatures.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 18, 4, 8),
              child: Text('سعة موارد الاشتراك', style: AppTypography.titleMedium),
            ),
            CustomSurfaceCard(
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var index = 0; index < quotaFeatures.length; index++) ...[
                    if (index > 0) const CustomDivider(extent: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            quotaFeatures[index]['name']?.toString() ??
                                quotaFeatures[index]['feature_key']?.toString() ??
                                'مورد',
                            style: AppTypography.titleSmall,
                          ),
                          const SizedBox(height: 7),
                          BillingResourceQuotaIndicator(
                            quota: Map<String, dynamic>.from(
                              quotaFeatures[index]['quota'] as Map,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 18, 4, 8),
            child: Text('الوصول السريع', style: AppTypography.titleMedium),
          ),
          CustomSurfaceCard(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                CustomButton.outline(
                  text: 'الاشتراكات والخطط',
                  prefix: Icons.workspace_premium_outlined,
                  onPressed: () => controller.selectWorkspaceTab(1),
                ),
                CustomButton.outline(
                  text: 'الفواتير',
                  prefix: Icons.receipt_long_outlined,
                  onPressed: () => controller.selectWorkspaceTab(2),
                ),
                CustomButton.outline(
                  text: 'النشاط المالي',
                  prefix: Icons.account_balance_wallet_outlined,
                  onPressed: () => controller.selectWorkspaceTab(3),
                ),
                CustomButton.outline(
                  text: 'بيانات الحساب',
                  prefix: Icons.business_outlined,
                  onPressed: () => controller.selectWorkspaceTab(4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      );
    });
  }
}

class _BillingAccountFact extends StatelessWidget {
  const _BillingAccountFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.labelSmall),
        const SizedBox(height: 3),
        Text(value, style: AppTypography.titleSmall),
      ],
    );
  }
}
