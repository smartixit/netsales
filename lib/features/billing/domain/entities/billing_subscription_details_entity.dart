import 'package:netsales/features/billing/domain/entities/billing_cursor_page_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_event_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_trial_policy_entity.dart';

class BillingSubscriptionDetailsEntity {
  const BillingSubscriptionDetailsEntity({
    required this.subscription,
    required this.invoices,
    required this.events,
    this.trialPolicy,
  });

  final BillingSubscriptionEntity subscription;
  final BillingTrialPolicyEntity? trialPolicy;
  final List<BillingInvoiceEntity> invoices;
  final BillingCursorPageEntity<BillingSubscriptionEventEntity> events;
}
