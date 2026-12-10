import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_contact_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_account_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_entitlement_feature_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_resource_quota_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_price_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_feature_entity.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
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
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_account_profile_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_overview_due_invoice_card.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_overview_quota_section.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_overview_subscription_card.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_plan_card.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_statement_currency_card.dart';

Widget _harness({required double width, required Widget child}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    builder: (context, _) => MaterialApp(
      theme: AppThemes.light,
      darkTheme: AppThemes.dark,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: SingleChildScrollView(
              child: Padding(padding: const EdgeInsets.all(12), child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

void _setViewport(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width * 2, 1800 * 2);
  tester.view.devicePixelRatio = 2;
}

void main() {
  const currency = BillingCurrencyEntity(
    currencyId: 3,
    code: 'YER',
    name: 'الريال اليمني',
    decimalPlaces: 2,
  );

  final account = BillingAccountEntity(
    billingAccountId: 8,
    networkId: 5,
    accountNumber: 'BA-0008',
    legalName: 'شبكة الواحة الذكية',
    status: 'ACTIVE',
    defaultCurrency: currency,
    billingEmail: 'finance@example.com',
    taxNumber: 'TAX-001',
    billingAddress: 'صنعاء، اليمن',
    paymentTermsDays: 14,
    contacts: const [
      BillingAccountContactEntity(
        contactId: 19,
        name: 'مسؤول الحسابات',
        email: 'finance@example.com',
        phone: '+967777000111',
        isPrimary: true,
        receivesInvoices: true,
      ),
    ],
  );

  late BillingController controller;

  setUp(() {
    final repository = _UnusedBillingRepository();
    controller = BillingController(
      useCases: BillingUseCases(repository),
      getPlans: GetBillingPlansUseCase(repository),
      getSubscriptions: GetBillingSubscriptionsUseCase(repository),
      getSubscriptionDetails: GetBillingSubscriptionDetailsUseCase(repository),
      getSubscriptionEvents: GetBillingSubscriptionEventsUseCase(repository),
      getUsage: GetBillingUsageUseCase(repository),
      getEntitlements: GetBillingEntitlementsUseCase(repository),
      getTrialEligibility: GetBillingTrialEligibilityUseCase(repository),
      purchaseSubscription: PurchaseBillingSubscriptionUseCase(repository),
      cancelSubscription: CancelBillingSubscriptionUseCase(repository),
      networkId: () => 5,
    );
    controller.accounts.add(account);
  });

  tearDown(() {
    controller.onClose();
  });

  for (final width in [320.0, 360.0, 375.0, 430.0, 768.0, 1024.0, 1440.0]) {
    testWidgets('Billing overview cards fit ${width.toInt()}dp', (
      tester,
    ) async {
      _setViewport(tester, width);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _harness(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BillingOverviewSubscriptionCard(
                subscription: BillingSubscriptionEntity(
                  billingSubscriptionId: 74,
                  billingAccountId: 8,
                  planId: 4,
                  priceId: 13,
                  status: 'ACTIVE',
                  statusLabel: 'نشط',
                  currentPeriodStart: '2026-12-01',
                  currentPeriodEnd: '2027-01-01',
                  planName: 'Growth',
                  planKey: 'growth',
                ),
                onOpenSubscription: () {},
              ),
              const SizedBox(height: 12),
              BillingOverviewDueInvoiceCard(
                invoice: BillingInvoiceEntity(
                  invoiceId: 42,
                  invoiceNumber: 'INV-0042',
                  billingAccountId: 8,
                  status: 'OPEN',
                  statusLabel: 'مستحقة',
                  currency: currency,
                  totalMinor: 7800000,
                  paidMinor: 1000000,
                  creditedMinor: 0,
                  remainingMinor: 6600000,
                  pendingPaymentMinor: 1200000,
                  pendingPayment: '12000.00',
                  availableToSubmitMinor: 5400000,
                  availableToSubmit: '54000.00',
                  canSubmitPayment: true,
                  remaining: '66000.00',
                  paid: '10000.00',
                ),
                currencyCode: 'YER',
                decimalPlaces: 2,
                canSubmitPayment: true,
                hasPendingPayment: true,
                hasPaymentMethods: true,
                isMutating: false,
                onDetails: () {},
                onPay: () {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('اشتراك الشبكة الحالي'), findsOneWidget);
      expect(find.text('المدفوع المعتمد'), findsOneWidget);
    });
  }

  for (final width in [320.0, 375.0, 768.0, 1024.0, 1440.0]) {
    testWidgets('Quota and statement cards fit ${width.toInt()}dp', (
      tester,
    ) async {
      _setViewport(tester, width);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _harness(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BillingOverviewQuotaSection(
                features: [
                  BillingEntitlementFeatureEntity(
                    featureKey: 'max_pos',
                    name: 'نقاط البيع',
                    available: true,
                    quota: BillingResourceQuotaEntity(
                      used: 2,
                      limit: 5,
                      remaining: 3,
                      utilizationPercent: 40,
                      unlimited: false,
                      exhausted: false,
                    ),
                  ),
                  BillingEntitlementFeatureEntity(
                    featureKey: 'max_members',
                    name: 'أعضاء الشبكة',
                    available: true,
                    quota: BillingResourceQuotaEntity(
                      used: 5,
                      limit: 20,
                      remaining: 15,
                      utilizationPercent: 25,
                      unlimited: false,
                      exhausted: false,
                    ),
                  ),
                  const BillingEntitlementFeatureEntity(
                    featureKey: 'reports_access',
                    name: 'التقارير',
                    available: true,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              BillingStatementCurrencyCard(
                balance: {
                  'opening_receivable': '1000.00',
                  'invoiced': '5000.00',
                  'verified_payments': '2000.00',
                  'credits_applied': '500.00',
                  'closing_receivable': '3500.00',
                  'closing_customer_credit': '250.00',
                  'closing_refundable_credit': '100.00',
                  'currency': {
                    'currency_id': 3,
                    'code': 'YER',
                    'name': 'الريال اليمني',
                    'decimal_places': 2,
                  },
                },
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('الذمم المستحقة الختامية'), findsOneWidget);
      expect(find.text('استخدام مزايا الخطة'), findsOneWidget);
    });
  }

  for (final width in [320.0, 375.0, 768.0, 1024.0, 1440.0]) {
    testWidgets('Account profile and plan cards fit ${width.toInt()}dp', (
      tester,
    ) async {
      _setViewport(tester, width);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _harness(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BillingAccountProfileSection(
                controller: controller,
                account: account,
              ),
              const SizedBox(height: 16),
              BillingPlanCard(
                plan: BillingPlanEntity(
                  planId: 4,
                  planKey: 'growth',
                  name: 'Growth',
                  description: 'خطة تشغيلية متقدمة للشبكات.',
                  isActive: true,
                  versionNumber: 2,
                  features: const [
                    BillingPlanFeatureEntity(
                      featureKey: 'max_pos',
                      name: 'نقاط البيع',
                      featureType: 'QUOTA',
                    ),
                    BillingPlanFeatureEntity(
                      featureKey: 'max_members',
                      name: 'أعضاء الشبكة',
                      featureType: 'QUOTA',
                    ),
                  ],
                  prices: [
                    BillingPlanPriceEntity(
                      priceId: 13,
                      currency: currency,
                      unitAmount: '66000.00',
                      unitAmountMinor: 6600000,
                      billingInterval: 'MONTH',
                      billingIntervalLabel: 'شهري',
                      isActive: true,
                    ),
                    BillingPlanPriceEntity(
                      priceId: 14,
                      currency: const BillingCurrencyEntity(
                        currencyId: 4,
                        code: 'USD',
                        name: 'US Dollar',
                        decimalPlaces: 2,
                      ),
                      unitAmount: '66.00',
                      unitAmountMinor: 6600,
                      billingInterval: 'MONTH',
                      billingIntervalLabel: 'Monthly',
                      isActive: true,
                    ),
                  ],
                ),
                currencyId: 3,
                isMutating: false,
                onSelectPrice: (_) {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('بيانات حساب الفوترة'), findsOneWidget);
      expect(find.text('جهات الاتصال'), findsOneWidget);
      expect(find.text('شهري'), findsOneWidget);
      expect(find.text('Monthly'), findsNothing);
    });
  }
}

class _UnusedBillingRepository implements BillingRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
