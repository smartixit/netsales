import 'dart:typed_data';

import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/models/api_response.dart';
import 'package:netsales/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:netsales/features/billing/data/models/billing_account_model.dart';
import 'package:netsales/features/billing/data/models/billing_currency_model.dart';
import 'package:netsales/features/billing/data/models/billing_entitlements_model.dart';
import 'package:netsales/features/billing/data/models/billing_trial_eligibility_model.dart';
import 'package:netsales/features/billing/data/models/billing_model_values.dart';
import 'package:netsales/features/billing/data/models/billing_invoice_model.dart';
import 'package:netsales/features/billing/data/models/billing_invoice_page_model.dart';
import 'package:netsales/features/billing/data/models/billing_invoice_query_model.dart';
import 'package:netsales/features/billing/data/models/billing_payment_method_model.dart';
import 'package:netsales/features/billing/data/models/billing_collection_query_model.dart';
import 'package:netsales/features/billing/data/models/billing_cursor_page_model.dart';
import 'package:netsales/features/billing/data/models/billing_plan_model.dart';
import 'package:netsales/features/billing/data/models/billing_subscription_model.dart';
import 'package:netsales/features/billing/data/models/billing_subscription_event_model.dart';
import 'package:netsales/features/billing/data/models/billing_subscription_details_model.dart';
import 'package:netsales/features/billing/data/models/billing_usage_aggregate_model.dart';
import 'package:netsales/features/billing/data/models/billing_payment_model.dart';
import 'package:netsales/features/billing/data/models/billing_credit_note_model.dart';
import 'package:netsales/features/billing/data/models/billing_refund_model.dart';

import 'package:netsales/features/billing/domain/entities/billing_account_contact_input_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_update_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_collection_query_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_details_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_event_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_usage_aggregate_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payment_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_credit_note_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_refund_entity.dart';

import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_cursor_page_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_query_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payment_method_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_entitlements_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_trial_eligibility_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';

class BillingRepositoryImpl implements BillingRepository {
  const BillingRepositoryImpl(this.remote);
  final BillingRemoteDataSource remote;

  void _ensureResponseData(ApiResponse<Map<String, dynamic>> response) {
    if (!response.success) {
      final message = response.message.trim().isNotEmpty
          ? response.message
          : 'تعذر إتمام طلب الفوترة.';
      throw AppException(
        message,
        code: 'BILLING_REQUEST_FAILED',
        details: response.errors,
      );
    }
    if (response.data == null) {
      throw const AppException(
        'لم تُرجع استجابة الفوترة البيانات المطلوبة.',
        code: 'BILLING_RESPONSE_DATA_MISSING',
      );
    }
  }

  BillingPayload _unwrap(
    ApiResponse<Map<String, dynamic>> response, {
    bool allowEmptyData = false,
  }) {
    if (!response.success) {
      final message = response.message.trim().isNotEmpty
          ? response.message
          : 'تعذر إتمام طلب الفوترة.';
      throw AppException(
        message,
        code: 'BILLING_REQUEST_FAILED',
        details: response.errors,
      );
    }

    if (response.data == null && !allowEmptyData) {
      throw const AppException(
        'لم تُرجع استجابة الفوترة البيانات المطلوبة.',
        code: 'BILLING_RESPONSE_DATA_MISSING',
      );
    }

    return BillingPayload.fromJson(
      response.data == null
          ? const <String, dynamic>{}
          : Map<String, dynamic>.from(response.data!),
      message: response.message,
    );
  }

  BillingCursorPageEntity<T> _typedPage<T>(
    ApiResponse<Map<String, dynamic>> response,
    T Function(Map<String, dynamic>) mapItem, {
    required String fallback,
    required String code,
  }) {
    _ensureResponseData(response);
    try {
      return BillingCursorPageModel<T>.fromJson(
        response.data!,
        mapItem: mapItem,
        responseNextCursor: response.nextCursor,
        responseMeta: response.meta,
      );
    } on FormatException catch (error) {
      throw AppException(fallback, code: code, details: error.message);
    }
  }

  @override
  Future<List<BillingCurrencyEntity>> getCurrencies() async {
    final payload = _unwrap(await remote.getCurrencies());
    final rawCurrencies =
        payload.data['data'] ?? payload.data['items'] ?? payload.data;
    return BillingModelValues.maps(rawCurrencies)
        .map(BillingCurrencyModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<List<BillingAccountEntity>> getNetworkAccounts(int id) async {
    final payload = _unwrap(await remote.getNetworkAccounts(id));
    var rawAccounts =
        payload.data['data'] ?? payload.data['items'] ?? payload.data;
    if (rawAccounts is Map) {
      rawAccounts = rawAccounts['data'] ?? rawAccounts['items'];
    }
    return BillingModelValues.maps(rawAccounts)
        .map(BillingAccountModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<BillingPayload> createNetworkAccount(
    int networkId,
    int currencyId,
  ) async => _unwrap(await remote.createNetworkAccount(networkId, currencyId));
  @override
  Future<BillingAccountEntity> getAccount(int id) async {
    final payload = _unwrap(await remote.getAccount(id));
    final rawAccount = payload.data['data'] ?? payload.data;
    return BillingAccountModel.fromJson(BillingModelValues.map(rawAccount));
  }

  @override
  Future<BillingPayload> updateAccount(
    int id,
    BillingAccountUpdateEntity input,
  ) async => _unwrap(
    await remote.updateAccount(id, {
      'legal_name': input.legalName,
      'billing_email': input.billingEmail,
      'tax_number': input.taxNumber,
      'billing_address': input.billingAddress,
      'payment_terms_days': input.paymentTermsDays,
    }),
  );

  @override
  Future<BillingPayload> createContact(
    int id,
    BillingAccountContactInputEntity input,
  ) async => _unwrap(
    await remote.createContact(id, {
      'name': input.name,
      'email': input.email,
      'phone': input.phone,
      if (input.isPrimary != null) 'is_primary': input.isPrimary,
      if (input.receivesInvoices != null)
        'receives_invoices': input.receivesInvoices,
    }),
  );

  @override
  Future<BillingPayload> updateContact(
    int id,
    int contactId,
    BillingAccountContactInputEntity input,
  ) async => _unwrap(
    await remote.updateContact(id, contactId, {
      'name': input.name,
      'email': input.email,
      'phone': input.phone,
      if (input.isPrimary != null) 'is_primary': input.isPrimary,
      if (input.receivesInvoices != null)
        'receives_invoices': input.receivesInvoices,
    }),
  );
  @override
  Future<BillingPayload> deleteContact(int id, int contactId) async =>
      _unwrap(await remote.deleteContact(id, contactId), allowEmptyData: true);
  @override
  Future<BillingCursorPageEntity<BillingPlanEntity>> getPlans(
    int id,
    BillingCollectionQueryEntity query,
  ) async {
    final response = await remote.getPlans(
      id,
      BillingCollectionQueryModel.fromEntity(query),
    );
    return _typedPage(
      response,
      BillingPlanModel.fromJson,
      fallback: 'استجابة قائمة الخطط غير صالحة.',
      code: 'BILLING_PLANS_PAGE_INVALID',
    );
  }

  @override
  Future<BillingEntitlementsEntity> getEntitlements(int id) async {
    final response = await remote.getEntitlements(id);
    _ensureResponseData(response);
    return BillingEntitlementsModel.fromJson(
      BillingModelValues.map(response.data),
    );
  }

  @override
  Future<BillingPayload> getReportsCatalog(int networkId) async =>
      _unwrap(await remote.getReportsCatalog(networkId));
  @override
  Future<BillingPayload> getBillingReport(
    int networkId,
    String type,
    Map<String, dynamic> query,
  ) async => _unwrap(await remote.getBillingReport(networkId, type, query));
  @override
  Future<BillingPayload> getBillingReportSummary(
    int networkId,
    String type,
    Map<String, dynamic> query,
  ) async =>
      _unwrap(await remote.getBillingReportSummary(networkId, type, query));
  @override
  Future<Uint8List> exportBillingReport(
    int id,
    String type,
    Map<String, dynamic> query,
  ) => remote.exportBillingReport(id, type, query);
  @override
  Future<BillingTrialEligibilityEntity> getTrialEligibility(
    int id,
    int priceId,
  ) async {
    final response = await remote.getTrialEligibility(id, priceId);
    _ensureResponseData(response);
    return BillingTrialEligibilityModel.fromJson(
      BillingModelValues.map(response.data),
    );
  }

  @override
  Future<BillingPayload> purchase(int id, int priceId) async =>
      _unwrap(await remote.purchase(id, priceId));
  @override
  Future<BillingCursorPageEntity<BillingSubscriptionEntity>> getSubscriptions(
    int id,
    BillingCollectionQueryEntity query,
  ) async {
    final response = await remote.getSubscriptions(
      id,
      BillingCollectionQueryModel.fromEntity(query),
    );
    return _typedPage(
      response,
      BillingSubscriptionModel.fromJson,
      fallback: 'استجابة قائمة الاشتراكات غير صالحة.',
      code: 'BILLING_SUBSCRIPTIONS_PAGE_INVALID',
    );
  }

  @override
  Future<BillingSubscriptionDetailsEntity> getSubscription(int id) async {
    final response = await remote.getSubscription(id);
    _ensureResponseData(response);
    final raw = BillingModelValues.map(response.data!['data'] ?? response.data);
    try {
      return BillingSubscriptionDetailsModel.fromJson(
        raw,
        eventsNextCursor: response.nextCursor,
        eventsMeta: response.meta,
      );
    } on FormatException catch (error) {
      throw AppException(
        'استجابة تفاصيل الاشتراك غير صالحة.',
        code: 'BILLING_SUBSCRIPTION_DETAILS_INVALID',
        details: error.message,
      );
    }
  }

  @override
  Future<BillingCursorPageEntity<BillingSubscriptionEventEntity>>
  getSubscriptionEvents(int id, BillingCollectionQueryEntity query) async {
    final response = await remote.getSubscriptionEvents(
      id,
      BillingCollectionQueryModel.fromEntity(query),
    );
    return _typedPage(
      response,
      BillingSubscriptionEventModel.fromJson,
      fallback: 'استجابة أحداث الاشتراك غير صالحة.',
      code: 'BILLING_SUBSCRIPTION_EVENTS_INVALID',
    );
  }

  @override
  Future<BillingCursorPageEntity<BillingUsageAggregateEntity>> getUsage(
    int id,
    BillingCollectionQueryEntity query,
  ) async {
    final response = await remote.getUsage(
      id,
      BillingCollectionQueryModel.fromEntity(query),
    );
    return _typedPage(
      response,
      BillingUsageAggregateModel.fromJson,
      fallback: 'استجابة سجلات الاستخدام غير صالحة.',
      code: 'BILLING_USAGE_PAGE_INVALID',
    );
  }

  @override
  Future<BillingPayload> cancelSubscription(int id, bool atPeriodEnd) async =>
      _unwrap(await remote.cancelSubscription(id, atPeriodEnd));
  @override
  Future<BillingInvoiceEntity> getInvoice(int id) async {
    final response = await remote.getInvoice(id);
    _ensureResponseData(response);
    final rawInvoice = response.data!['data'] ?? response.data!;
    if (rawInvoice is! Map) {
      throw const AppException(
        'استجابة تفاصيل الفاتورة غير صالحة.',
        code: 'BILLING_INVOICE_RESPONSE_INVALID',
      );
    }
    return BillingInvoiceModel.fromJson(BillingModelValues.map(rawInvoice));
  }

  @override
  Future<BillingCursorPageEntity<BillingInvoiceEntity>> getInvoices(
    int id,
    BillingInvoiceQueryEntity query,
  ) async {
    final response = await remote.getInvoices(
      id,
      BillingInvoiceQueryModel.fromEntity(query),
    );
    _ensureResponseData(response);
    try {
      return BillingInvoicePageModel.fromJson(
        response.data!,
        responseNextCursor: response.nextCursor,
        responseMeta: response.meta,
      );
    } on FormatException catch (error) {
      throw AppException(
        'استجابة قائمة الفواتير غير صالحة.',
        code: 'BILLING_INVOICE_PAGE_INVALID',
        details: error.message,
      );
    }
  }

  @override
  Future<BillingCursorPageEntity<BillingCreditNoteEntity>> getCreditNotes(
    int id,
    BillingCollectionQueryEntity query,
  ) async => _typedPage(
    await remote.getCreditNotes(
      id,
      BillingCollectionQueryModel.fromEntity(query).toQueryParameters(),
    ),
    BillingCreditNoteModel.fromJson,
    fallback: 'استجابة قائمة الإشعارات الدائنة غير صالحة.',
    code: 'BILLING_CREDIT_NOTES_PAGE_INVALID',
  );
  @override
  Future<BillingCursorPageEntity<BillingRefundEntity>> getRefunds(
    int id,
    BillingCollectionQueryEntity query,
  ) async => _typedPage(
    await remote.getRefunds(
      id,
      BillingCollectionQueryModel.fromEntity(query).toQueryParameters(),
    ),
    BillingRefundModel.fromJson,
    fallback: 'استجابة قائمة الاستردادات غير صالحة.',
    code: 'BILLING_REFUNDS_PAGE_INVALID',
  );
  @override
  Future<List<BillingPaymentMethodEntity>> getPaymentMethods(int id) async {
    final response = await remote.getPaymentMethods(id);
    _ensureResponseData(response);
    var rawMethods =
        response.data!['data'] ?? response.data!['items'] ?? response.data;
    if (rawMethods is Map) {
      rawMethods = rawMethods['data'] ?? rawMethods['items'];
    }
    if (rawMethods is! List) {
      throw const AppException(
        'استجابة وسائل الدفع غير صالحة.',
        code: 'BILLING_PAYMENT_METHODS_RESPONSE_INVALID',
      );
    }
    return BillingModelValues.maps(rawMethods)
        .map(BillingPaymentMethodModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<BillingPayload> recordPayment(
    int invoiceId,
    int paymentMethodId,
    int amountMinor,
    String key,
    String? externalReference,
    String? proofPath,
  ) async => _unwrap(
    await remote.recordPayment(
      invoiceId,
      paymentMethodId,
      amountMinor,
      key,
      externalReference,
      proofPath,
    ),
  );
  @override
  Future<BillingPayload> getStatement(
    int id,
    Map<String, dynamic> query,
  ) async => _unwrap(await remote.getStatement(id, query));
  @override
  Future<BillingCursorPageEntity<BillingPaymentEntity>> getPayments(
    int id,
    BillingCollectionQueryEntity query,
  ) async => _typedPage(
    await remote.getPayments(
      id,
      BillingCollectionQueryModel.fromEntity(query).toQueryParameters(),
    ),
    BillingPaymentModel.fromJson,
    fallback: 'استجابة قائمة المدفوعات غير صالحة.',
    code: 'BILLING_PAYMENTS_PAGE_INVALID',
  );
}
