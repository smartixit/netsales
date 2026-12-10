import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_invoice_entity.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
import 'package:netsales/features/billing/domain/usecases/billing_use_cases.dart';
import 'package:netsales/features/billing/presentation/controllers/billing_controller.dart';

BillingInvoiceEntity _invoice({
  required int id,
  required int remainingMinor,
  required int pendingPaymentMinor,
  required int availableToSubmitMinor,
  required bool canSubmitPayment,
}) => BillingInvoiceEntity(
  invoiceId: id,
  invoiceNumber: 'INV-${id.toString().padLeft(4, '0')}',
  billingAccountId: 8,
  status: 'OPEN',
  currency: const BillingCurrencyEntity(
    currencyId: 3,
    code: 'YER',
    name: 'الريال اليمني',
    decimalPlaces: 2,
  ),
  totalMinor: remainingMinor,
  paidMinor: 0,
  creditedMinor: 0,
  remainingMinor: remainingMinor,
  pendingPaymentMinor: pendingPaymentMinor,
  availableToSubmitMinor: availableToSubmitMinor,
  canSubmitPayment: canSubmitPayment,
);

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
    controller.subscriptions
      ..clear()
      ..addAll([
        {'billing_subscription_id': 4, 'status': 'CANCELED'},
        {'billing_subscription_id': 5, 'status': 'TRIALING'},
        {'billing_subscription_id': 6, 'status': 'ACTIVE'},
      ]);

    expect(controller.currentSubscription?['billing_subscription_id'], 5);
  });

  test(
    'prioritizes a payment-eligible open invoice over a reserved request',
    () {
      controller.invoices
        ..clear()
        ..addAll([
          _invoice(
            id: 11,
            remainingMinor: 3000,
            pendingPaymentMinor: 3000,
            availableToSubmitMinor: 0,
            canSubmitPayment: false,
          ),
          _invoice(
            id: 12,
            remainingMinor: 5000,
            pendingPaymentMinor: 0,
            availableToSubmitMinor: 5000,
            canSubmitPayment: true,
          ),
        ]);

      expect(controller.payableInvoice?.invoiceId, 12);
      expect(controller.outstandingInvoice?.invoiceId, 12);
      expect(controller.canSubmitOutstandingInvoicePayment, isTrue);
      expect(controller.hasPendingPaymentForOutstandingInvoice, isFalse);
    },
  );

  test('keeps an invoice with payment under review visible as outstanding', () {
    controller.invoices
      ..clear()
      ..addAll([
        _invoice(
          id: 21,
          remainingMinor: 3000,
          pendingPaymentMinor: 3000,
          availableToSubmitMinor: 0,
          canSubmitPayment: false,
        ),
        _invoice(
          id: 22,
          remainingMinor: 0,
          pendingPaymentMinor: 0,
          availableToSubmitMinor: 0,
          canSubmitPayment: false,
        ),
      ]);

    expect(controller.payableInvoice, isNull);
    expect(controller.outstandingInvoice?.invoiceId, 21);
    expect(controller.canSubmitOutstandingInvoicePayment, isFalse);
    expect(controller.hasPendingPaymentForOutstandingInvoice, isTrue);
  });
}

class _UnusedBillingRepository implements BillingRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
