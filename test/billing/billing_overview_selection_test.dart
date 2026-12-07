import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/billing/domain/entities/billing_entitlement_feature_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_entitlements_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_resource_quota_entity.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
import 'package:netsales/features/billing/domain/usecases/billing_use_cases.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';

void main() {
  late BillingController controller;

  setUp(() {
    controller = BillingController(
      useCases: BillingUseCases(_UnusedBillingRepository()),
      networkId: () => 5,
    );
  });

  tearDown(() => controller.onClose());

  test('selects a current subscription and skips ended history', () {
    controller.subscriptions..clear()..addAll([
      {'billing_subscription_id': 4, 'status': 'CANCELED'},
      {'billing_subscription_id': 5, 'status': 'TRIALING'},
      {'billing_subscription_id': 6, 'status': 'ACTIVE'},
    ]);

    expect(controller.currentSubscription?['billing_subscription_id'], 5);
  });

  test('prioritizes a payment-eligible open invoice over a reserved request', () {
    controller.invoices..clear()..addAll([
      {
        'invoice_id': 11,
        'remaining_minor': '3000',
        'pending_payment_minor': '3000',
        'available_to_submit_minor': '0',
        'can_submit_payment': false,
      },
      {
        'invoice_id': 12,
        'remaining_minor': '5000',
        'pending_payment_minor': '0',
        'available_to_submit_minor': '5000',
        'can_submit_payment': true,
      },
    ]);

    expect(controller.payableInvoice?['invoice_id'], 12);
    expect(controller.outstandingInvoice?['invoice_id'], 12);
    expect(controller.canSubmitOutstandingInvoicePayment, isTrue);
    expect(controller.hasPendingPaymentForOutstandingInvoice, isFalse);
  });

  test('keeps an invoice with payment under review visible as outstanding', () {
    controller.invoices..clear()..addAll([
      {
        'invoice_id': 21,
        'remaining_minor': '3000',
        'pending_payment_minor': '3000',
        'available_to_submit_minor': '0',
        'can_submit_payment': false,
      },
      {
        'invoice_id': 22,
        'remaining_minor': '0',
        'pending_payment_minor': '0',
        'available_to_submit_minor': '0',
        'can_submit_payment': false,
      },
    ]);

    expect(controller.payableInvoice, isNull);
    expect(controller.outstandingInvoice?['invoice_id'], 21);
    expect(controller.canSubmitOutstandingInvoicePayment, isFalse);
    expect(controller.hasPendingPaymentForOutstandingInvoice, isTrue);
  });

  test('provides lifecycle events from oldest to newest for the timeline', () {
    controller.eventsPage.items..clear()..addAll([
      {'event_type': 'PAYMENT_SUCCEEDED'},
      {'event_type': 'TRIAL_STARTED'},
    ]);

    expect(
      controller.chronologicalEventRows.map((event) => event['event_type']),
      ['TRIAL_STARTED', 'PAYMENT_SUCCEEDED'],
    );
  });

  test('returns only features carrying server resource quota snapshots', () {
    controller.entitlements.value = BillingEntitlementsEntity(
      features: [
        BillingEntitlementFeatureEntity(
          featureKey: 'max_pos',
          name: 'نقاط البيع',
          available: true,
          quota: BillingResourceQuotaEntity(
            used: 2,
            limit: 5,
            remaining: 3,
            unlimited: false,
            exhausted: false,
          ),
        ),
        const BillingEntitlementFeatureEntity(
          featureKey: 'reports_access',
          name: 'التقارير',
          available: true,
        ),
        BillingEntitlementFeatureEntity(
          featureKey: 'max_members',
          name: 'الأعضاء',
          available: true,
          quota: BillingResourceQuotaEntity(
            used: 3,
            limit: 10,
            remaining: 7,
            unlimited: false,
            exhausted: false,
          ),
        ),
      ],
    );

    expect(
      controller.resourceQuotaFeatures.map((item) => item.featureKey),
      ['max_pos', 'max_members'],
    );
  });
}

class _UnusedBillingRepository implements BillingRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
