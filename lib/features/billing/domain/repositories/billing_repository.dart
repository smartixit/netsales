import 'dart:typed_data';

import 'package:netsales/features/billing/domain/entities/billing_account_contact_input_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_update_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_cursor_page_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_query_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payment_method_entity.dart';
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
  Future<BillingPayload> getPlans(int accountId, Map<String, dynamic> query);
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
  Future<BillingPayload> getSubscriptions(
    int accountId,
    Map<String, dynamic> query,
  );
  Future<BillingPayload> getSubscription(int subscriptionId);
  Future<BillingPayload> getSubscriptionEvents(
    int subscriptionId,
    Map<String, dynamic> query,
  );
  Future<BillingPayload> getUsage(
    int subscriptionId,
    Map<String, dynamic> query,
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
  Future<BillingPayload> getPayments(int accountId, Map<String, dynamic> query);
  Future<BillingPayload> getCreditNotes(
    int accountId,
    Map<String, dynamic> query,
  );
  Future<BillingPayload> getRefunds(int accountId, Map<String, dynamic> query);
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
