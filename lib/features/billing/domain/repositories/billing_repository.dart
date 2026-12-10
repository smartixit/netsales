import 'dart:typed_data';

import 'package:netsales/features/billing/domain/entities/billing_collection_query_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_details_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_event_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_usage_aggregate_entity.dart';

import 'package:netsales/features/billing/domain/entities/billing_account_contact_input_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_update_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_cursor_page_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_query_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payment_method_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payment_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_credit_note_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_refund_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_entitlements_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_trial_eligibility_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payload.dart';

abstract interface class BillingRepository {
  Future<List<BillingCurrencyEntity>> getCurrencies();
  Future<List<BillingAccountEntity>> getNetworkAccounts(int networkId);
  Future<BillingPayload> createNetworkAccount(int networkId, int currencyId);
  Future<BillingAccountEntity> getAccount(int accountId);
  Future<BillingPayload> updateAccount(
    int accountId,
    BillingAccountUpdateEntity input,
  );
  Future<BillingPayload> createContact(
    int accountId,
    BillingAccountContactInputEntity input,
  );
  Future<BillingPayload> updateContact(
    int accountId,
    int contactId,
    BillingAccountContactInputEntity input,
  );
  Future<BillingPayload> deleteContact(int accountId, int contactId);
  Future<BillingCursorPageEntity<BillingPlanEntity>> getPlans(
    int accountId,
    BillingCollectionQueryEntity query,
  );
  Future<BillingEntitlementsEntity> getEntitlements(int accountId);
  Future<BillingPayload> getReportsCatalog(int networkId);
  Future<BillingPayload> getBillingReport(
    int networkId,
    String type,
    Map<String, dynamic> query,
  );
  Future<BillingPayload> getBillingReportSummary(
    int networkId,
    String type,
    Map<String, dynamic> query,
  );
  Future<Uint8List> exportBillingReport(
    int networkId,
    String type,
    Map<String, dynamic> query,
  );
  Future<BillingTrialEligibilityEntity> getTrialEligibility(
    int accountId,
    int priceId,
  );
  Future<BillingPayload> purchase(int accountId, int priceId);
  Future<BillingCursorPageEntity<BillingSubscriptionEntity>> getSubscriptions(
    int accountId,
    BillingCollectionQueryEntity query,
  );
  Future<BillingSubscriptionDetailsEntity> getSubscription(int subscriptionId);
  Future<BillingCursorPageEntity<BillingSubscriptionEventEntity>>
  getSubscriptionEvents(int subscriptionId, BillingCollectionQueryEntity query);
  Future<BillingCursorPageEntity<BillingUsageAggregateEntity>> getUsage(
    int subscriptionId,
    BillingCollectionQueryEntity query,
  );
  Future<BillingPayload> cancelSubscription(
    int subscriptionId,
    bool atPeriodEnd,
  );
  Future<BillingInvoiceEntity> getInvoice(int invoiceId);
  Future<BillingCursorPageEntity<BillingInvoiceEntity>> getInvoices(
    int accountId,
    BillingInvoiceQueryEntity query,
  );
  Future<BillingPayload> getStatement(
    int accountId,
    Map<String, dynamic> query,
  );
  Future<BillingCursorPageEntity<BillingPaymentEntity>> getPayments(
    int accountId,
    BillingCollectionQueryEntity query,
  );
  Future<BillingCursorPageEntity<BillingCreditNoteEntity>> getCreditNotes(
    int accountId,
    BillingCollectionQueryEntity query,
  );
  Future<BillingCursorPageEntity<BillingRefundEntity>> getRefunds(
    int accountId,
    BillingCollectionQueryEntity query,
  );
  Future<List<BillingPaymentMethodEntity>> getPaymentMethods(int accountId);
  Future<BillingPayload> recordPayment(
    int invoiceId,
    int paymentMethodId,
    int amountMinor,
    String idempotencyKey,
    String? externalReference,
    String? proofPath,
  );
}
