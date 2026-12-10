import 'dart:typed_data';

import 'package:netsales/features/billing/domain/entities/billing_account_contact_input_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_update_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_cursor_page_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_query_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payment_method_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_collection_query_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payment_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_credit_note_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_refund_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';

class BillingUseCases {
  const BillingUseCases(this.repository);
  final BillingRepository repository;
  Future<List<BillingCurrencyEntity>> currencies() =>
      repository.getCurrencies();
  Future<List<BillingAccountEntity>> accounts(int networkId) =>
      repository.getNetworkAccounts(networkId);
  Future<BillingPayload> createAccount(int networkId, int currencyId) =>
      repository.createNetworkAccount(networkId, currencyId);
  Future<BillingAccountEntity> account(int id) => repository.getAccount(id);
  Future<BillingPayload> updateAccount(
    int id,
    BillingAccountUpdateEntity input,
  ) => repository.updateAccount(id, input);
  Future<BillingPayload> createContact(
    int id,
    BillingAccountContactInputEntity input,
  ) => repository.createContact(id, input);
  Future<BillingPayload> updateContact(
    int id,
    int contactId,
    BillingAccountContactInputEntity input,
  ) => repository.updateContact(id, contactId, input);
  Future<BillingPayload> deleteContact(int id, int contactId) =>
      repository.deleteContact(id, contactId);
  Future<BillingPayload> reportsCatalog(int networkId) =>
      repository.getReportsCatalog(networkId);
  Future<BillingPayload> billingReport(
    int networkId,
    String type,
    Map<String, dynamic> query,
  ) => repository.getBillingReport(networkId, type, query);
  Future<BillingPayload> billingReportSummary(
    int networkId,
    String type,
    Map<String, dynamic> query,
  ) => repository.getBillingReportSummary(networkId, type, query);
  Future<Uint8List> exportBillingReport(
    int networkId,
    String type,
    Map<String, dynamic> query,
  ) => repository.exportBillingReport(networkId, type, query);
  Future<BillingInvoiceEntity> invoice(int id) => repository.getInvoice(id);
  Future<BillingCursorPageEntity<BillingInvoiceEntity>> invoices(
    int id,
    BillingInvoiceQueryEntity query,
  ) => repository.getInvoices(id, query);
  Future<BillingPayload> statement(int id, Map<String, dynamic> query) =>
      repository.getStatement(id, query);
  Future<BillingCursorPageEntity<BillingPaymentEntity>> payments(
    int id,
    BillingCollectionQueryEntity query,
  ) => repository.getPayments(id, query);
  Future<BillingCursorPageEntity<BillingCreditNoteEntity>> creditNotes(
    int id,
    BillingCollectionQueryEntity query,
  ) => repository.getCreditNotes(id, query);
  Future<BillingCursorPageEntity<BillingRefundEntity>> refunds(
    int id,
    BillingCollectionQueryEntity query,
  ) => repository.getRefunds(id, query);
  Future<List<BillingPaymentMethodEntity>> paymentMethods(int id) =>
      repository.getPaymentMethods(id);
  Future<BillingPayload> recordPayment(
    int invoiceId,
    int methodId,
    int amountMinor,
    String key,
    String? reference,
    String? proofPath,
  ) => repository.recordPayment(
    invoiceId,
    methodId,
    amountMinor,
    key,
    reference,
    proofPath,
  );
}
