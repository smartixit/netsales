import 'dart:async';

import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/enums/billing_status.dart';
import 'package:netsales/core/models/app_picked_file_model.dart';
import 'package:netsales/core/utils/idempotency_helper.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_contact_input_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_update_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_collection_query_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_cursor_page_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_details_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_event_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_usage_aggregate_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_entitlement_feature_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_entitlements_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_query_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payment_method_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payment_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_credit_note_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_refund_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/entities/billing_trial_eligibility_entity.dart';
import 'package:netsales/features/billing/domain/usecases/billing_use_cases.dart';
import 'package:netsales/features/billing/domain/usecases/get_billing_plans_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/get_billing_subscriptions_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/get_billing_subscription_details_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/get_billing_subscription_events_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/get_billing_usage_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/get_billing_entitlements_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/get_billing_trial_eligibility_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/purchase_billing_subscription_use_case.dart';
import 'package:netsales/features/billing/domain/usecases/cancel_billing_subscription_use_case.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_cursor_page_state.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_entity_cursor_page_state.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/lists/custom_collection_filter_state.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

class BillingController extends GetxController {
  BillingController({
    required this.useCases,
    required this.getPlans,
    required this.getSubscriptions,
    required this.getSubscriptionDetails,
    required this.getSubscriptionEvents,
    required this.getUsage,
    required this.getEntitlements,
    required this.getTrialEligibility,
    required this.purchaseSubscription,
    required this.cancelSubscription,
    required this.networkId,
    this.networkIdSignal,
  });

  final BillingUseCases useCases;
  final GetBillingPlansUseCase getPlans;
  final GetBillingSubscriptionsUseCase getSubscriptions;
  final GetBillingSubscriptionDetailsUseCase getSubscriptionDetails;
  final GetBillingSubscriptionEventsUseCase getSubscriptionEvents;
  final GetBillingUsageUseCase getUsage;
  final GetBillingEntitlementsUseCase getEntitlements;
  final GetBillingTrialEligibilityUseCase getTrialEligibility;
  final PurchaseBillingSubscriptionUseCase purchaseSubscription;
  final CancelBillingSubscriptionUseCase cancelSubscription;
  final int? Function() networkId;
  final RxnInt? networkIdSignal;
  Worker? _networkWorker;
  int? _loadedNetworkId;

  final activeTabIndex = 0.obs;
  final statementData = Rxn<Map<String, dynamic>>();
  final statementError = RxnString();
  final isStatementLoading = false.obs;
  int _statementRevision = 0;

  final accounts = <BillingAccountEntity>[].obs;
  final currencies = <BillingCurrencyEntity>[].obs;
  final selectedCurrencyId = RxnInt();

  final plansPage = BillingEntityCursorPage<BillingPlanEntity>(
    identityOf: (plan) => plan.planId,
  );
  final subscriptionsPage = BillingEntityCursorPage<BillingSubscriptionEntity>(
    identityOf: (subscription) => subscription.billingSubscriptionId,
  );
  final invoicesPage = BillingEntityCursorPage<BillingInvoiceEntity>(
    identityOf: (invoice) => invoice.invoiceId,
  );
  final paymentsPage = BillingEntityCursorPage<BillingPaymentEntity>(identityOf: (item) => item.paymentId);
  final creditNotesPage = BillingEntityCursorPage<BillingCreditNoteEntity>(identityOf: (item) => item.creditNoteId);
  final refundsPage = BillingEntityCursorPage<BillingRefundEntity>(identityOf: (item) => item.refundId);

  final plansFilter = CustomCollectionFilterState();
  final subscriptionsFilter = CustomCollectionFilterState(
    statusValues: [
      BillingStatus.incomplete.wireValue,
      BillingStatus.trialing.wireValue,
      BillingStatus.active.wireValue,
      BillingStatus.pastDue.wireValue,
      BillingStatus.paused.wireValue,
      BillingStatus.suspended.wireValue,
      BillingStatus.canceled.wireValue,
      BillingStatus.expired.wireValue,
    ],
  );
  final invoicesFilter = CustomCollectionFilterState(
    statusValues: [
      BillingStatus.draft.wireValue,
      BillingStatus.open.wireValue,
      BillingStatus.partiallyPaid.wireValue,
      BillingStatus.partiallyCredited.wireValue,
      BillingStatus.paid.wireValue,
      BillingStatus.credited.wireValue,
      BillingStatus.uncollectible.wireValue,
      BillingStatus.voided.wireValue,
    ],
  );
  final paymentsFilter = CustomCollectionFilterState(
    statusValues: [
      BillingStatus.pendingReview.wireValue,
      BillingStatus.verified.wireValue,
      BillingStatus.failed.wireValue,
      BillingStatus.rejected.wireValue,
      BillingStatus.refunded.wireValue,
      BillingStatus.partiallyRefunded.wireValue,
    ],
  );
  final creditNotesFilter = CustomCollectionFilterState(
    statusValues: [
      BillingStatus.issued.wireValue,
      BillingStatus.partiallyRefunded.wireValue,
      BillingStatus.refunded.wireValue,
    ],
  );
  final refundsFilter = CustomCollectionFilterState(
    statusValues: [
      BillingStatus.pending.wireValue,
      BillingStatus.completed.wireValue,
    ],
  );

  List<CustomCollectionFilterState> get _collectionFilters => [
    plansFilter,
    subscriptionsFilter,
    invoicesFilter,
    paymentsFilter,
    creditNotesFilter,
    refundsFilter,
  ];

  RxList<BillingPlanEntity> get plans => plansPage.items;
  RxList<BillingSubscriptionEntity> get subscriptions =>
      subscriptionsPage.items;
  RxList<BillingInvoiceEntity> get invoices => invoicesPage.items;
  RxList<BillingPaymentEntity> get payments => paymentsPage.items;
  RxList<BillingCreditNoteEntity> get creditNotes => creditNotesPage.items;
  RxList<BillingRefundEntity> get refunds => refundsPage.items;
  List<BillingSubscriptionEventEntity> get chronologicalEventRows =>
      eventRows.reversed.toList(growable: false);

  BillingSubscriptionEntity? get currentSubscription =>
      subscriptions.firstWhereOrNull((subscription) {
        final status = BillingStatus.fromWire(subscription.status);
        return switch (status) {
          BillingStatus.incomplete ||
          BillingStatus.trialing ||
          BillingStatus.active ||
          BillingStatus.pastDue ||
          BillingStatus.paused => true,
          _ => false,
        };
      });

  BillingInvoiceEntity? get outstandingInvoice =>
      payableInvoice ??
      invoices.firstWhereOrNull((invoice) => invoice.remainingMinor > 0);

  BillingInvoiceEntity? get payableInvoice => invoices.firstWhereOrNull(
    (invoice) =>
        invoice.canSubmitPayment && (invoice.availableToSubmitMinor ?? 0) > 0,
  );

  bool get canSubmitOutstandingInvoicePayment {
    final outstanding = outstandingInvoice;
    final payable = payableInvoice;
    return outstanding != null &&
        payable != null &&
        outstanding.invoiceId == payable.invoiceId;
  }

  bool get hasPendingPaymentForOutstandingInvoice =>
      (outstandingInvoice?.pendingPaymentMinor ?? 0) > 0;

  List<BillingEntitlementFeatureEntity> get resourceQuotaFeatures =>
      entitlements.value?.features
          .where((feature) => feature.quota != null)
          .toList(growable: false) ??
      const <BillingEntitlementFeatureEntity>[];

  List<BillingCurrencyEntity> get availableAccountCurrencies {
    final usedCurrencyIds = accounts
        .map((billingAccount) => billingAccount.defaultCurrency.currencyId)
        .toSet();

    return currencies
        .where((currency) => !usedCurrencyIds.contains(currency.currencyId))
        .toList(growable: false);
  }

  final paymentMethods = <BillingPaymentMethodEntity>[].obs;
  final selectedPaymentMethodId = RxnInt();
  final paymentProof = Rxn<AppPickedFileModel>();
  final entitlements = Rxn<BillingEntitlementsEntity>();
  final account = Rxn<BillingAccountEntity>();
  final errorMessage = RxnString();
  final isLoading = false.obs;
  final isMutating = false.obs;
  final selectedAccountId = RxnInt();

  final subscriptionDetails = Rxn<BillingSubscriptionDetailsEntity>();
  final subscriptionInvoices = <BillingInvoiceEntity>[].obs;
  final invoiceDetails = Rxn<BillingInvoiceEntity>();
  final invoiceDetailsError = RxnString();
  final isInvoiceDetailsLoading = false.obs;
  int _invoiceDetailsRevision = 0;
  final eventsPage = BillingEntityCursorPage<BillingSubscriptionEventEntity>(
    identityOf: (event) => event.eventId,
  );
  final usagePage = BillingEntityCursorPage<BillingUsageAggregateEntity>(
    identityOf: (usage) => usage.usageAggregateId,
  );
  RxList<BillingSubscriptionEventEntity> get eventRows => eventsPage.items;
  RxList<BillingUsageAggregateEntity> get usageRows => usagePage.items;

  int _revision = 0;
  int _detailsRevision = 0;
  int? _detailsSubscriptionId;

  Map<String, dynamic> _object(BillingPayload payload) {
    final value = payload.data['data'] ?? payload.data;
    return value is Map<dynamic, dynamic>
        ? Map<String, dynamic>.from(value)
        : payload.data;
  }

  Map<String, dynamic> _page(BillingPayload payload) => _object(payload);

  void _invalidateAccountPages({required bool clearItems}) {
    for (final page in [paymentsPage, creditNotesPage, refundsPage]) {
      if (clearItems) {
        page.reset();
      } else {
        page.beginRefresh();
      }
    }
    if (clearItems) {
      plansPage.reset();
      subscriptionsPage.reset();
      invoicesPage.reset();
    } else {
      plansPage.beginRefresh();
      subscriptionsPage.beginRefresh();
      invoicesPage.beginRefresh();
    }
  }

  void _resetCollectionFilters() {
    for (final filter in _collectionFilters) {
      filter.reset();
    }
  }

  Map<String, dynamic> _firstPageQuery(CustomCollectionFilterState filter) => {
    'per_page': 25,
    ...filter.queryParameters,
  };

  Future<void> _refreshCollection({
    required BillingCursorPageState page,
    required CustomCollectionFilterState filter,
    required Future<BillingPayload> Function(Map<String, dynamic>) fetchPage,
    required String fallback,
  }) async {
    final accountId = selectedAccountId.value;
    final requestNetworkId = networkId();
    if (accountId == null || requestNetworkId == null) return;

    final controllerRevision = _revision;
    final pageRevision = page.beginRefresh();
    try {
      final payload = await fetchPage(_firstPageQuery(filter));
      if (controllerRevision != _revision ||
          accountId != selectedAccountId.value ||
          requestNetworkId != networkId() ||
          pageRevision != page.revision) {
        return;
      }
      page.replace(_page(payload));
    } catch (error) {
      if (controllerRevision == _revision &&
          accountId == selectedAccountId.value &&
          requestNetworkId == networkId() &&
          pageRevision == page.revision) {
        page.failFirstPage(
          AppException.sanitizeMessage(error, fallback: fallback),
          revision: pageRevision,
        );
      }
    }
  }

  Future<void> _refreshEntityCollection<T>({
    required BillingEntityCursorPage<T> page,
    required CustomCollectionFilterState filter,
    required Future<BillingCursorPageEntity<T>> Function(
      BillingCollectionQueryEntity query,
    )
    fetchPage,
    required String fallback,
  }) async {
    final accountId = selectedAccountId.value;
    final requestNetworkId = networkId();
    if (accountId == null || requestNetworkId == null) return;

    final controllerRevision = _revision;
    final pageRevision = page.beginRefresh();
    final query = BillingCollectionQueryEntity(
      perPage: 25,
      search: filter.search,
      status: filter.selectedStatus.value,
    );

    try {
      final result = await fetchPage(query);
      if (controllerRevision != _revision ||
          accountId != selectedAccountId.value ||
          requestNetworkId != networkId() ||
          pageRevision != page.revision) {
        return;
      }
      page.replace(result, revision: pageRevision);
    } catch (error) {
      if (controllerRevision == _revision &&
          accountId == selectedAccountId.value &&
          requestNetworkId == networkId() &&
          pageRevision == page.revision) {
        page.failFirstPage(
          AppException.sanitizeMessage(error, fallback: fallback),
          revision: pageRevision,
        );
      }
    }
  }

  void searchPlans(String value) =>
      plansFilter.onSearchChanged(value, refreshPlans);
  void searchSubscriptions(String value) =>
      subscriptionsFilter.onSearchChanged(value, refreshSubscriptions);
  void searchInvoices(String value) =>
      invoicesFilter.onSearchChanged(value, refreshInvoices);
  void searchPayments(String value) =>
      paymentsFilter.onSearchChanged(value, refreshPayments);
  void searchCreditNotes(String value) =>
      creditNotesFilter.onSearchChanged(value, refreshCreditNotes);
  void searchRefunds(String value) =>
      refundsFilter.onSearchChanged(value, refreshRefunds);

  void setSubscriptionStatus(String? value) => unawaited(
    subscriptionsFilter.onStatusChanged(value, refreshSubscriptions),
  );
  void setInvoiceStatus(String? value) =>
      unawaited(invoicesFilter.onStatusChanged(value, refreshInvoices));
  void setPaymentStatus(String? value) =>
      unawaited(paymentsFilter.onStatusChanged(value, refreshPayments));
  void setCreditNoteStatus(String? value) =>
      unawaited(creditNotesFilter.onStatusChanged(value, refreshCreditNotes));
  void setRefundStatus(String? value) =>
      unawaited(refundsFilter.onStatusChanged(value, refreshRefunds));

  Future<void> refreshPlans() => _refreshEntityCollection<BillingPlanEntity>(
    page: plansPage,
    filter: plansFilter,
    fetchPage: (query) => getPlans(selectedAccountId.value!, query),
    fallback: 'تعذر تحديث الخطط المطابقة.',
  );
  Future<void> refreshSubscriptions() =>
      _refreshEntityCollection<BillingSubscriptionEntity>(
        page: subscriptionsPage,
        filter: subscriptionsFilter,
        fetchPage: (query) => getSubscriptions(selectedAccountId.value!, query),
        fallback: 'تعذر تحديث الاشتراكات المطابقة.',
      );
  BillingInvoiceQueryEntity _invoiceQuery({String? cursor}) =>
      BillingInvoiceQueryEntity(
        perPage: 25,
        cursor: cursor,
        search: invoicesFilter.search,
        status: invoicesFilter.selectedStatus.value,
      );

  Future<void> refreshInvoices() async {
    final accountId = selectedAccountId.value;
    final requestNetworkId = networkId();
    if (accountId == null || requestNetworkId == null) return;

    final controllerRevision = _revision;
    final pageRevision = invoicesPage.beginRefresh();
    try {
      final page = await useCases.invoices(accountId, _invoiceQuery());
      if (controllerRevision != _revision ||
          accountId != selectedAccountId.value ||
          requestNetworkId != networkId() ||
          pageRevision != invoicesPage.revision) {
        return;
      }
      invoicesPage.replace(page, revision: pageRevision);
    } catch (error) {
      if (controllerRevision == _revision &&
          accountId == selectedAccountId.value &&
          requestNetworkId == networkId() &&
          pageRevision == invoicesPage.revision) {
        invoicesPage.failFirstPage(
          AppException.sanitizeMessage(
            error,
            fallback: 'تعذر تحديث الفواتير المطابقة.',
          ),
          revision: pageRevision,
        );
      }
    }
  }

  Future<void> refreshPayments() => _refreshCollection(
    page: paymentsPage,
    filter: paymentsFilter,
    fetchPage: (query) => useCases.payments(selectedAccountId.value!, query),
    fallback: 'تعذر تحديث المدفوعات المطابقة.',
  );
  Future<void> refreshCreditNotes() => _refreshCollection(
    page: creditNotesPage,
    filter: creditNotesFilter,
    fetchPage: (query) => useCases.creditNotes(selectedAccountId.value!, query),
    fallback: 'تعذر تحديث الإشعارات الدائنة المطابقة.',
  );
  Future<void> refreshRefunds() => _refreshCollection(
    page: refundsPage,
    filter: refundsFilter,
    fetchPage: (query) => useCases.refunds(selectedAccountId.value!, query),
    fallback: 'تعذر تحديث الاستردادات المطابقة.',
  );

  void _clearSubscriptionDetails() {
    _detailsRevision++;
    _detailsSubscriptionId = null;
    subscriptionDetails.value = null;
    subscriptionInvoices.clear();
    eventsPage.reset();
    usagePage.reset();
  }

  @override
  void onInit() {
    super.onInit();
    final signal = networkIdSignal;
    if (signal != null) {
      _networkWorker = ever<int?>(signal, (_) => unawaited(load()));
    }
    unawaited(load());
  }

  @override
  void onClose() {
    _networkWorker?.dispose();
    for (final filter in _collectionFilters) {
      filter.dispose();
    }
    super.onClose();
  }

  void _clearAccountPaymentMethods() {
    paymentMethods.clear();
    selectedPaymentMethodId.value = null;
    paymentProof.value = null;
  }

  void _clearWorkspaceData() {
    _resetCollectionFilters();
    activeTabIndex.value = 0;
    invoiceDetails.value = null;
    invoiceDetailsError.value = null;
    _invoiceDetailsRevision++;
    isInvoiceDetailsLoading.value = false;
    statementData.value = null;
    statementError.value = null;
    _statementRevision++;
    isStatementLoading.value = false;
    accounts.clear();
    selectedAccountId.value = null;
    account.value = null;
    entitlements.value = null;
    paymentMethods.clear();
    selectedPaymentMethodId.value = null;
    paymentProof.value = null;
    _invalidateAccountPages(clearItems: true);
    _clearSubscriptionDetails();
  }

  Future<void> load() async {
    final revision = ++_revision;
    final network = networkId();
    if (network == null) {
      _loadedNetworkId = null;
      _clearWorkspaceData();
      isLoading.value = false;
      errorMessage.value = 'حدد الشبكة أولاً.';
      return;
    }
    if (_loadedNetworkId != network) {
      _clearWorkspaceData();
      _loadedNetworkId = network;
    }
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final results = await Future.wait<Object>([
        useCases.accounts(network),
        useCases.currencies(),
      ]);
      if (revision != _revision || network != networkId()) return;

      accounts.assignAll(results[0] as List<BillingAccountEntity>);
      currencies.assignAll(results[1] as List<BillingCurrencyEntity>);

      final availableCurrencies = accounts.isEmpty
          ? currencies
          : availableAccountCurrencies;
      final selectedCurrencyIsAvailable = availableCurrencies.any(
        (currency) => currency.currencyId == selectedCurrencyId.value,
      );
      if (availableCurrencies.isNotEmpty && !selectedCurrencyIsAvailable) {
        selectedCurrencyId.value = availableCurrencies.first.currencyId;
      }

      if (accounts.isEmpty) {
        _resetCollectionFilters();
        selectedAccountId.value = null;
        account.value = null;
        entitlements.value = null;
        _clearAccountPaymentMethods();
        statementData.value = null;
        statementError.value = null;
        _statementRevision++;
        isStatementLoading.value = false;
        invoiceDetails.value = null;
        invoiceDetailsError.value = null;
        _invoiceDetailsRevision++;
        isInvoiceDetailsLoading.value = false;
        _invalidateAccountPages(clearItems: true);
        _clearSubscriptionDetails();
        return;
      }

      final previousAccountId = selectedAccountId.value;
      final chosen =
          accounts.firstWhereOrNull(
            (row) => row.billingAccountId == previousAccountId,
          ) ??
          accounts.first;
      final chosenId = chosen.billingAccountId;
      if (previousAccountId != chosenId) {
        _resetCollectionFilters();
        account.value = null;
        entitlements.value = null;
        _clearAccountPaymentMethods();
        _invalidateAccountPages(clearItems: true);
        _clearSubscriptionDetails();
      }
      selectedAccountId.value = chosenId;
      await loadAccountData(revision: revision);
    } catch (error) {
      if (revision == _revision) {
        errorMessage.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل بيانات الفوترة.',
        );
      }
    } finally {
      if (revision == _revision) isLoading.value = false;
    }
  }

  Future<void> _executeBillingMutation({
    required String loadingMessage,
    required String errorTitle,
    required String errorFallback,
    required Future<BillingPayload> Function() mutation,
    Future<void> Function()? refreshAfterSuccess,
  }) async {
    if (isMutating.value || isClosed) return;

    var succeeded = false;
    var refreshFailed = false;
    String? serverSuccessMessage;
    isMutating.value = true;
    try {
      try {
        await CustomAnimationOverlay.showLoading(message: loadingMessage);
        final result = await mutation();
        serverSuccessMessage = result.message;
        succeeded = true;
      } on AppException catch (error) {
        if (!isClosed) {
          errorMessage.value = error.message;
          CustomSnackbar.show(
            title: errorTitle,
            message: error.message,
            type: SnackType.error,
          );
        }
      } catch (error) {
        if (!isClosed) {
          final message = AppException.sanitizeMessage(
            error,
            fallback: errorFallback,
          );
          errorMessage.value = message;
          CustomSnackbar.show(
            title: errorTitle,
            message: message,
            type: SnackType.error,
          );
        }
      } finally {
        if (CustomAnimationOverlay.isShowing) {
          await CustomAnimationOverlay.hide();
        }
      }

      if (!succeeded || isClosed) return;

      if (refreshAfterSuccess != null) {
        try {
          await refreshAfterSuccess();
        } catch (_) {
          refreshFailed = true;
        }
      }

      try {
        await CustomAnimationOverlay.showSuccess(
          message: serverSuccessMessage ?? '',
        );
      } catch (_) {
        CustomSnackbar.show(
          title: 'تم تنفيذ العملية',
          message: serverSuccessMessage ?? '',
          type: SnackType.info,
        );
      }

      if (refreshFailed && !isClosed) {
        CustomSnackbar.show(
          title: 'تم تنفيذ العملية',
          message: 'تم حفظ التغيير على الخادم، لكن تعذر تحديث بعض البيانات المعروضة.',
          type: SnackType.warning,
        );
      }
    } finally {
      if (!isClosed) isMutating.value = false;
    }
  }

  Future<void> createAccount() async {
    final network = networkId();
    final currencyId = selectedCurrencyId.value;
    if (network == null || currencyId == null || isMutating.value) return;

    await _executeBillingMutation(
      loadingMessage: 'جاري إنشاء حساب الفوترة...',
      errorTitle: 'تعذر إنشاء حساب الفوترة',
      errorFallback: 'تعذر إنشاء حساب الفوترة.',
      mutation: () => useCases.createAccount(network, currencyId),
      refreshAfterSuccess: load,
    );
  }

  Future<void> selectAccount(int? id) async {
    if (id == null || id == selectedAccountId.value) return;
    _resetCollectionFilters();
    selectedAccountId.value = id;
    statementData.value = null;
    statementError.value = null;
    _statementRevision++;
    isStatementLoading.value = false;
    invoiceDetails.value = null;
    invoiceDetailsError.value = null;
    _invoiceDetailsRevision++;
    isInvoiceDetailsLoading.value = false;
    account.value = null;
    entitlements.value = null;
    _clearAccountPaymentMethods();
    _invalidateAccountPages(clearItems: true);
    _clearSubscriptionDetails();
    await loadAccountData();
  }

  Future<void> loadAccountData({int? revision}) async {
    final id = selectedAccountId.value;
    final requestNetworkId = networkId();
    if (id == null || requestNetworkId == null) return;

    final currentRevision = revision ?? ++_revision;
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final results = await Future.wait<Object>([
        useCases.account(id),
        getEntitlements(id),
        useCases.paymentMethods(id),
      ]);

      if (currentRevision != _revision ||
          id != selectedAccountId.value ||
          requestNetworkId != networkId()) {
        return;
      }

      account.value = results[0] as BillingAccountEntity;
      entitlements.value = results[1] as BillingEntitlementsEntity;
      paymentMethods.assignAll(results[2] as List<BillingPaymentMethodEntity>);

      if (selectedPaymentMethodId.value == null ||
          !paymentMethods.any(
            (method) => method.paymentMethodId == selectedPaymentMethodId.value,
          )) {
        selectedPaymentMethodId.value = paymentMethods.isEmpty
            ? null
            : paymentMethods.first.paymentMethodId;
      }

      await _loadTabData(activeTabIndex.value);
    } catch (error) {
      if (currentRevision == _revision &&
          id == selectedAccountId.value &&
          requestNetworkId == networkId()) {
        errorMessage.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل بيانات حساب الفوترة.',
        );
      }
    } finally {
      if (currentRevision == _revision) isLoading.value = false;
    }
  }

  void openReports() {
    if (isClosed) return;
    Get.toNamed<void>(AppRoutes.networkBillingReports);
  }

  Future<void> selectWorkspaceTab(int index) async {
    if (index < 0 || index > 4 || index == activeTabIndex.value) return;
    activeTabIndex.value = index;
    await _loadTabData(index);
  }

  Future<void> refreshActiveTab() =>
      _loadTabData(activeTabIndex.value, forceRefresh: true);

  Future<void> _loadTabData(int index, {bool forceRefresh = false}) async {
    bool shouldLoad({
      required bool isLoadingFirstPage,
      required bool hasLoadedFirstPage,
      required String? firstPageError,
    }) {
      if (isLoadingFirstPage) return false;
      return forceRefresh || !hasLoadedFirstPage || firstPageError != null;
    }

    switch (index) {
      case 0:
        await Future.wait([
          if (shouldLoad(
            isLoadingFirstPage: invoicesPage.isLoadingFirstPage.value,
            hasLoadedFirstPage: invoicesPage.hasLoadedFirstPage,
            firstPageError: invoicesPage.firstPageError.value,
          ))
            refreshInvoices(),
          if (shouldLoad(
            isLoadingFirstPage: subscriptionsPage.isLoadingFirstPage.value,
            hasLoadedFirstPage: subscriptionsPage.hasLoadedFirstPage,
            firstPageError: subscriptionsPage.firstPageError.value,
          ))
            refreshSubscriptions(),
        ]);
        return;
      case 1:
        await Future.wait([
          if (shouldLoad(
            isLoadingFirstPage: plansPage.isLoadingFirstPage.value,
            hasLoadedFirstPage: plansPage.hasLoadedFirstPage,
            firstPageError: plansPage.firstPageError.value,
          ))
            refreshPlans(),
          if (shouldLoad(
            isLoadingFirstPage: subscriptionsPage.isLoadingFirstPage.value,
            hasLoadedFirstPage: subscriptionsPage.hasLoadedFirstPage,
            firstPageError: subscriptionsPage.firstPageError.value,
          ))
            refreshSubscriptions(),
        ]);
        return;
      case 2:
        if (shouldLoad(
          isLoadingFirstPage: invoicesPage.isLoadingFirstPage.value,
          hasLoadedFirstPage: invoicesPage.hasLoadedFirstPage,
          firstPageError: invoicesPage.firstPageError.value,
        )) {
          await refreshInvoices();
        }
        return;
      case 3:
        await Future.wait([
          if (shouldLoad(
            isLoadingFirstPage: paymentsPage.isLoadingFirstPage.value,
            hasLoadedFirstPage: paymentsPage.hasLoadedFirstPage,
            firstPageError: paymentsPage.firstPageError.value,
          ))
            refreshPayments(),
          if (shouldLoad(
            isLoadingFirstPage: creditNotesPage.isLoadingFirstPage.value,
            hasLoadedFirstPage: creditNotesPage.hasLoadedFirstPage,
            firstPageError: creditNotesPage.firstPageError.value,
          ))
            refreshCreditNotes(),
          if (shouldLoad(
            isLoadingFirstPage: refundsPage.isLoadingFirstPage.value,
            hasLoadedFirstPage: refundsPage.hasLoadedFirstPage,
            firstPageError: refundsPage.firstPageError.value,
          ))
            refreshRefunds(),
          loadStatement(),
        ]);
        return;
      default:
        return;
    }
  }

  Future<void> loadStatement() async {
    final id = selectedAccountId.value;
    final requestNetworkId = networkId();
    if (id == null || requestNetworkId == null) return;

    final revision = ++_statementRevision;
    statementError.value = null;
    isStatementLoading.value = true;
    try {
      final payload = await useCases.statement(id, const {});
      if (revision != _statementRevision ||
          id != selectedAccountId.value ||
          requestNetworkId != networkId()) {
        return;
      }
      statementData.value = _object(payload);
    } catch (error) {
      if (revision == _statementRevision &&
          id == selectedAccountId.value &&
          requestNetworkId == networkId()) {
        statementError.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل كشف النشاط المالي.',
        );
      }
    } finally {
      if (revision == _statementRevision) isStatementLoading.value = false;
    }
  }

  Future<void> _loadMorePage({
    required BillingCursorPageState state,
    required Future<BillingPayload> Function(Map<String, dynamic> query)
    fetchPage,
    required String fallback,
    int perPage = 25,
    bool Function()? additionalGuard,
  }) async {
    final accountId = selectedAccountId.value;
    final requestNetworkId = networkId();
    final cursor = state.nextCursor;
    if (accountId == null ||
        requestNetworkId == null ||
        cursor == null ||
        cursor.isEmpty ||
        !state.hasMore ||
        state.isLoadingMore.value ||
        state.isLoadingFirstPage.value ||
        isLoading.value) {
      return;
    }

    final controllerRevision = _revision;
    final pageRevision = state.revision;
    state.isLoadingMore.value = true;
    state.loadMoreError.value = null;

    try {
      final payload = await fetchPage({'per_page': perPage, 'cursor': cursor});
      if (controllerRevision != _revision ||
          accountId != selectedAccountId.value ||
          requestNetworkId != networkId() ||
          pageRevision != state.revision ||
          (additionalGuard != null && !additionalGuard())) {
        return;
      }
      state.append(
        _page(payload),
        revision: pageRevision,
        requestedCursor: cursor,
      );
    } catch (error) {
      if (controllerRevision == _revision &&
          accountId == selectedAccountId.value &&
          requestNetworkId == networkId() &&
          pageRevision == state.revision &&
          (additionalGuard == null || additionalGuard())) {
        state.loadMoreError.value = AppException.sanitizeMessage(
          error,
          fallback: fallback,
        );
      }
    } finally {
      if (controllerRevision == _revision && pageRevision == state.revision) {
        state.isLoadingMore.value = false;
      }
    }
  }

  Future<void> _loadMoreEntityPage<T>({
    required BillingEntityCursorPage<T> state,
    required Future<BillingCursorPageEntity<T>> Function(
      BillingCollectionQueryEntity query,
    )
    fetchPage,
    required String fallback,
    int perPage = 25,
    bool Function()? additionalGuard,
  }) async {
    final accountId = selectedAccountId.value;
    final requestNetworkId = networkId();
    final cursor = state.nextCursor;
    if (accountId == null ||
        requestNetworkId == null ||
        cursor == null ||
        cursor.isEmpty ||
        !state.hasMore ||
        state.isLoadingMore.value ||
        isLoading.value) {
      return;
    }

    final controllerRevision = _revision;
    final pageRevision = state.revision;
    state.isLoadingMore.value = true;
    state.loadMoreError.value = null;
    final query = BillingCollectionQueryEntity(
      perPage: perPage,
      cursor: cursor,
    );

    try {
      final page = await fetchPage(query);
      if (controllerRevision != _revision ||
          accountId != selectedAccountId.value ||
          requestNetworkId != networkId() ||
          pageRevision != state.revision ||
          (additionalGuard != null && !additionalGuard())) {
        return;
      }
      state.append(page, revision: pageRevision, requestedCursor: cursor);
    } catch (error) {
      if (controllerRevision == _revision &&
          accountId == selectedAccountId.value &&
          requestNetworkId == networkId() &&
          pageRevision == state.revision &&
          (additionalGuard == null || additionalGuard())) {
        state.loadMoreError.value = AppException.sanitizeMessage(
          error,
          fallback: fallback,
        );
      }
    } finally {
      if (controllerRevision == _revision && pageRevision == state.revision) {
        state.isLoadingMore.value = false;
      }
    }
  }

  Future<void> loadMorePlans() {
    final accountId = selectedAccountId.value;
    if (accountId == null) return Future<void>.value();
    return _loadMoreEntityPage<BillingPlanEntity>(
      state: plansPage,
      fetchPage: (query) => getPlans(
        accountId,
        BillingCollectionQueryEntity(
          perPage: query.perPage,
          cursor: query.cursor,
          search: plansFilter.search,
          status: plansFilter.selectedStatus.value,
        ),
      ),
      fallback: 'تعذر تحميل بقية الخطط.',
    );
  }

  Future<void> loadMoreSubscriptions() {
    final accountId = selectedAccountId.value;
    if (accountId == null) return Future<void>.value();
    return _loadMoreEntityPage<BillingSubscriptionEntity>(
      state: subscriptionsPage,
      fetchPage: (query) => getSubscriptions(
        accountId,
        BillingCollectionQueryEntity(
          perPage: query.perPage,
          cursor: query.cursor,
          search: subscriptionsFilter.search,
          status: subscriptionsFilter.selectedStatus.value,
        ),
      ),
      fallback: 'تعذر تحميل بقية الاشتراكات.',
    );
  }

  Future<void> loadMoreInvoices() async {
    final accountId = selectedAccountId.value;
    final requestNetworkId = networkId();
    final cursor = invoicesPage.nextCursor;
    if (accountId == null ||
        requestNetworkId == null ||
        cursor == null ||
        cursor.isEmpty ||
        !invoicesPage.hasMore ||
        invoicesPage.isLoadingMore.value ||
        isLoading.value) {
      return;
    }

    final controllerRevision = _revision;
    final pageRevision = invoicesPage.revision;
    invoicesPage.isLoadingMore.value = true;
    invoicesPage.loadMoreError.value = null;

    try {
      final page = await useCases.invoices(
        accountId,
        _invoiceQuery(cursor: cursor),
      );
      if (controllerRevision != _revision ||
          accountId != selectedAccountId.value ||
          requestNetworkId != networkId() ||
          pageRevision != invoicesPage.revision) {
        return;
      }
      invoicesPage.append(
        page,
        revision: pageRevision,
        requestedCursor: cursor,
      );
    } catch (error) {
      if (controllerRevision == _revision &&
          accountId == selectedAccountId.value &&
          requestNetworkId == networkId() &&
          pageRevision == invoicesPage.revision) {
        invoicesPage.loadMoreError.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل بقية الفواتير.',
        );
      }
    } finally {
      if (controllerRevision == _revision &&
          pageRevision == invoicesPage.revision) {
        invoicesPage.isLoadingMore.value = false;
      }
    }
  }

  Future<void> loadMorePayments() {
    final accountId = selectedAccountId.value;
    if (accountId == null) return Future<void>.value();
    return _loadMorePage(
      state: paymentsPage,
      fetchPage: (query) => useCases.payments(accountId, {
        ...paymentsFilter.queryParameters,
        ...query,
      }),
      fallback: 'تعذر تحميل بقية المدفوعات.',
    );
  }

  Future<void> loadMoreCreditNotes() {
    final accountId = selectedAccountId.value;
    if (accountId == null) return Future<void>.value();
    return _loadMorePage(
      state: creditNotesPage,
      fetchPage: (query) => useCases.creditNotes(accountId, {
        ...creditNotesFilter.queryParameters,
        ...query,
      }),
      fallback: 'تعذر تحميل بقية الإشعارات الدائنة.',
    );
  }

  Future<void> loadMoreRefunds() {
    final accountId = selectedAccountId.value;
    if (accountId == null) return Future<void>.value();
    return _loadMorePage(
      state: refundsPage,
      fetchPage: (query) => useCases.refunds(accountId, {
        ...refundsFilter.queryParameters,
        ...query,
      }),
      fallback: 'تعذر تحميل بقية الاستردادات.',
    );
  }

  Future<BillingTrialEligibilityEntity?> checkTrial(int priceId) async {
    final id = selectedAccountId.value;
    final revision = _revision;
    final network = networkId();
    if (id == null || network == null) return null;
    try {
      final eligibility = await getTrialEligibility(id, priceId);
      if (revision != _revision ||
          id != selectedAccountId.value ||
          network != networkId()) {
        return null;
      }
      return eligibility;
    } catch (error) {
      errorMessage.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر التحقق من أهلية الفترة التجريبية.',
      );
      return null;
    }
  }

  Future<void> loadInvoiceDetails(int id) async {
    final revision = ++_invoiceDetailsRevision;
    final accountId = selectedAccountId.value;
    final requestNetworkId = networkId();
    if (accountId == null || requestNetworkId == null) return;

    invoiceDetails.value = null;
    invoiceDetailsError.value = null;
    isInvoiceDetailsLoading.value = true;
    try {
      final payload = await useCases.invoice(id);
      if (revision != _invoiceDetailsRevision ||
          accountId != selectedAccountId.value ||
          requestNetworkId != networkId()) {
        return;
      }
      invoiceDetails.value = payload;
    } catch (error) {
      if (revision == _invoiceDetailsRevision &&
          accountId == selectedAccountId.value &&
          requestNetworkId == networkId()) {
        invoiceDetailsError.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل تفاصيل الفاتورة.',
        );
      }
    } finally {
      if (revision == _invoiceDetailsRevision) {
        isInvoiceDetailsLoading.value = false;
      }
    }
  }

  Future<void> loadSubscriptionDetails(int id) async {
    final detailsRevision = ++_detailsRevision;
    _detailsSubscriptionId = id;
    errorMessage.value = null;
    subscriptionDetails.value = null;
    subscriptionInvoices.clear();
    eventsPage.reset();
    usagePage.reset();
    final requestNetworkId = networkId();

    try {
      final values = await Future.wait<Object>([
        getSubscriptionDetails(id),
        getUsage(id, const BillingCollectionQueryEntity(perPage: 30)),
      ]);
      if (detailsRevision != _detailsRevision ||
          id != _detailsSubscriptionId ||
          requestNetworkId != networkId()) {
        return;
      }

      final detail = values[0] as BillingSubscriptionDetailsEntity;
      final usage =
          values[1] as BillingCursorPageEntity<BillingUsageAggregateEntity>;
      subscriptionDetails.value = detail;
      subscriptionInvoices.assignAll(detail.invoices);
      eventsPage.replace(detail.events, revision: eventsPage.revision);
      usagePage.replace(usage, revision: usagePage.revision);
    } catch (error) {
      if (detailsRevision == _detailsRevision &&
          id == _detailsSubscriptionId &&
          requestNetworkId == networkId()) {
        errorMessage.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل تفاصيل الاشتراك والاستخدام.',
        );
      }
    }
  }

  Future<void> loadMoreEvents() {
    final id = _detailsSubscriptionId;
    final detailsRevision = _detailsRevision;
    if (id == null) return Future<void>.value();
    return _loadMoreEntityPage<BillingSubscriptionEventEntity>(
      state: eventsPage,
      perPage: 30,
      fetchPage: (query) => getSubscriptionEvents(id, query),
      fallback: 'تعذر تحميل بقية أحداث الاشتراك.',
      additionalGuard: () =>
          detailsRevision == _detailsRevision && id == _detailsSubscriptionId,
    );
  }

  Future<void> loadMoreUsage() {
    final id = _detailsSubscriptionId;
    final detailsRevision = _detailsRevision;
    if (id == null) return Future<void>.value();
    return _loadMoreEntityPage<BillingUsageAggregateEntity>(
      state: usagePage,
      perPage: 30,
      fetchPage: (query) => getUsage(id, query),
      fallback: 'تعذر تحميل بقية سجلات الاستخدام.',
      additionalGuard: () =>
          detailsRevision == _detailsRevision && id == _detailsSubscriptionId,
    );
  }

  Future<void> updateAccount(BillingAccountUpdateEntity input) async {
    final id = selectedAccountId.value;
    if (id == null || isMutating.value) return;

    await _executeBillingMutation(
      loadingMessage: 'جاري تحديث حساب الفوترة...',
      errorTitle: 'تعذر تحديث حساب الفوترة',
      errorFallback: 'تعذر تحديث حساب الفوترة.',
      mutation: () => useCases.updateAccount(id, input),
      refreshAfterSuccess: loadAccountData,
    );
  }

  Future<void> createContact(BillingAccountContactInputEntity input) async {
    final id = selectedAccountId.value;
    if (id == null || isMutating.value) return;

    await _executeBillingMutation(
      loadingMessage: 'جاري إضافة جهة الاتصال...',
      errorTitle: 'تعذرت إضافة جهة الاتصال',
      errorFallback: 'تعذرت إضافة جهة الاتصال.',
      mutation: () => useCases.createContact(id, input),
      refreshAfterSuccess: loadAccountData,
    );
  }

  Future<void> updateContact(
    int contactId,
    BillingAccountContactInputEntity input,
  ) async {
    final id = selectedAccountId.value;
    if (id == null || isMutating.value) return;

    await _executeBillingMutation(
      loadingMessage: 'جاري تحديث جهة الاتصال...',
      errorTitle: 'تعذر تحديث جهة الاتصال',
      errorFallback: 'تعذر تحديث جهة الاتصال.',
      mutation: () => useCases.updateContact(id, contactId, input),
      refreshAfterSuccess: loadAccountData,
    );
  }

  Future<void> deleteContact(int contactId) async {
    final id = selectedAccountId.value;
    if (id == null || isMutating.value) return;

    await _executeBillingMutation(
      loadingMessage: 'جاري حذف جهة الاتصال...',
      errorTitle: 'تعذر حذف جهة الاتصال',
      errorFallback: 'تعذر حذف جهة الاتصال.',
      mutation: () => useCases.deleteContact(id, contactId),
      refreshAfterSuccess: loadAccountData,
    );
  }

  Future<void> purchase(int priceId) async {
    final id = selectedAccountId.value;
    if (id == null || isMutating.value) return;

    final subscriptionsWereLoaded = subscriptionsPage.hasLoadedFirstPage;
    final invoicesWereLoaded = invoicesPage.hasLoadedFirstPage;

    await _executeBillingMutation(
      loadingMessage: 'جاري إنشاء الاشتراك...',
      errorTitle: 'تعذر إنشاء الاشتراك',
      errorFallback: 'تعذر إنشاء الاشتراك.',
      mutation: () => purchaseSubscription(id, priceId),
      refreshAfterSuccess: () async {
        await loadAccountData();
        if (subscriptionsWereLoaded) await refreshSubscriptions();
        if (invoicesWereLoaded) await refreshInvoices();
      },
    );
  }

  Future<void> recordPayment(
    int invoiceId,
    int paymentMethodId,
    int amountMinor,
    String? externalReference,
    String? proofPath,
  ) async {
    if (isMutating.value) return;
    final paymentsWereLoaded = paymentsPage.hasLoadedFirstPage;

    await _executeBillingMutation(
      loadingMessage: 'جاري تسجيل طلب الدفع...',
      errorTitle: 'تعذر تسجيل طلب الدفع',
      errorFallback: 'تعذر تسجيل طلب الدفع.',
      mutation: () async {
        final key = IdempotencyHelper.generate('billing-payment');
        return useCases.recordPayment(
          invoiceId,
          paymentMethodId,
          amountMinor,
          key,
          externalReference,
          proofPath,
        );
      },
      refreshAfterSuccess: () async {
        await loadAccountData();
        await refreshInvoices();
        if (paymentsWereLoaded) await refreshPayments();
      },
    );
  }

  Future<void> cancel(int id, {required bool atPeriodEnd}) async {
    if (isMutating.value) return;
    final subscriptionsWereLoaded = subscriptionsPage.revision > 0;

    await _executeBillingMutation(
      loadingMessage: atPeriodEnd
          ? 'جاري جدولة إلغاء الاشتراك...'
          : 'جاري إلغاء الاشتراك...',
      errorTitle: 'تعذر إلغاء الاشتراك',
      errorFallback: 'تعذر إلغاء الاشتراك.',
      mutation: () => cancelSubscription(id, atPeriodEnd),
      refreshAfterSuccess: () async {
        await loadAccountData();
        if (subscriptionsWereLoaded) await refreshSubscriptions();
      },
    );
  }
}
