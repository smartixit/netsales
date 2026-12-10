import 'package:netsales/features/billing/data/models/billing_cursor_page_model.dart';
import 'package:netsales/features/billing/data/models/billing_invoice_model.dart';
import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/data/models/billing_subscription_event_model.dart';
import 'package:netsales/features/billing/data/models/billing_subscription_model.dart';
import 'package:netsales/features/billing/data/models/billing_trial_policy_model.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_details_entity.dart';

class BillingSubscriptionDetailsModel extends BillingSubscriptionDetailsEntity {
  const BillingSubscriptionDetailsModel({
    required super.subscription,
    required super.invoices,
    required super.events,
    super.trialPolicy,
  });

  factory BillingSubscriptionDetailsModel.fromJson(
    Map<String, dynamic> json, {
    String? eventsNextCursor,
    Map<String, dynamic>? eventsMeta,
  }) {
    final subscriptionJson = BillingModelValues.map(json['subscription']);
    final subscription = subscriptionJson.isEmpty ? json : subscriptionJson;
    final invoicesJson = _invoiceRows(json['invoices']);
    final rawEvents = BillingModelValues.map(json['events']);
    final policy = _trialPolicy(json, subscription);

    return BillingSubscriptionDetailsModel(
      subscription: BillingSubscriptionModel.fromJson(subscription),
      trialPolicy: policy,
      invoices: invoicesJson
          .map(BillingInvoiceModel.fromJson)
          .toList(growable: false),
      events: BillingCursorPageModel<BillingSubscriptionEventModel>.fromJson(
        rawEvents.isEmpty
            ? const <String, dynamic>{'data': <Object?>[]}
            : rawEvents,
        mapItem: BillingSubscriptionEventModel.fromJson,
        responseNextCursor: eventsNextCursor,
        responseMeta: eventsMeta,
      ),
    );
  }

  static List<Map<String, dynamic>> _invoiceRows(Object? value) {
    if (value is Map) {
      final page = BillingModelValues.map(value);
      value = page['data'] ?? page['items'];
    }
    return BillingModelValues.maps(value);
  }

  static BillingTrialPolicyModel? _trialPolicy(
    Map<String, dynamic> detail,
    Map<String, dynamic> subscription,
  ) {
    final redemption = BillingModelValues.map(detail['trial_redemption']);
    final policy = BillingModelValues.map(detail['trial_policy_snapshot']);
    final version = BillingModelValues.map(redemption['policy_version']);
    if (redemption.isEmpty && policy.isEmpty) return null;

    final entitlementConfig = BillingModelValues.map(
      policy['entitlement_config'] ?? version['entitlement_config'],
    );
    final startTrigger = policy['start_trigger'] ?? version['start_trigger'];
    return BillingTrialPolicyModel.fromJson({
      'status': redemption['status'] ?? subscription['status'],
      'redemption_scope':
          redemption['redemption_scope'] ?? policy['redemption_scope'],
      'start':
          detail['trial_start'] ??
          detail['trial_start_at'] ??
          subscription['trial_start'],
      'end':
          detail['trial_end'] ??
          detail['trial_end_at'] ??
          subscription['trial_end'],
      'start_at':
          detail['trial_start_at'] ??
          detail['trial_start'] ??
          subscription['trial_start'],
      'end_at':
          detail['trial_end_at'] ??
          detail['trial_end'] ??
          subscription['trial_end'],
      'server_now': detail['server_now'] ?? subscription['server_now'],
      'duration_value': policy['duration_value'] ?? version['duration_value'],
      'duration_unit': policy['duration_unit'] ?? version['duration_unit'],
      'start_trigger': startTrigger,
      'eligibility_mode':
          policy['eligibility_mode'] ?? version['eligibility_mode'],
      'requires_manual_approval':
          policy['requires_manual_approval'] ??
          version['requires_manual_approval'] ??
          false,
      'end_behavior': policy['end_behavior'] ?? version['end_behavior'],
      'entitlement_mode':
          policy['entitlement_mode'] ??
          version['entitlement_mode'] ??
          'FULL_PLAN',
      'allowed_features':
          entitlementConfig['allowed_features'] ??
          policy['allowed_features'] ??
          const <Object?>[],
      'awaiting_first_activation':
          detail['awaiting_first_activation'] ??
          redemption['awaiting_first_activation'] ??
          subscription['awaiting_first_activation'] ??
          false,
      'adjustments': redemption['adjustments'] ?? const <Object?>[],
    });
  }
}
