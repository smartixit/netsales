import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/models/api_response.dart';
import 'package:netsales/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:netsales/features/billing/data/models/billing_collection_query_model.dart';

import 'package:netsales/features/billing/data/repositories/billing_repository_impl.dart';
import 'package:netsales/features/billing/domain/entities/billing_collection_query_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_event_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_usage_aggregate_entity.dart';

void main() {
  group('Typed subscription and plan repository contracts', () {
    test('serializes collection filters and cursor at the data boundary', () {
      const model = BillingCollectionQueryModel(
        perPage: 40,
        cursor: 'cursor-next',
        search: 'Growth',
        status: 'ACTIVE',
      );

      expect(model.toQueryParameters(), {
        'per_page': 40,
        'cursor': 'cursor-next',
        'search': 'Growth',
        'status': 'ACTIVE',
      });
      expect(
        BillingCollectionQueryModel.fromEntity(
          const BillingCollectionQueryEntity(
            perPage: 40,
            cursor: 'cursor-next',
            search: ' Growth ',
            status: 'ACTIVE',
          ),
        ).toQueryParameters(),
        {
          'per_page': 40,
          'cursor': 'cursor-next',
          'search': 'Growth',
          'status': 'ACTIVE',
        },
      );
    });

    test(
      'maps plan list, price, currency and features into typed records',
      () async {
        final remote = _BillingRemoteDataSource(
          plansResponse: _success({
            'data': [
              {
                'plan_id': 4,
                'plan_key': 'growth',
                'name': 'Growth',
                'description': 'Advanced plan',
                'is_public': true,
                'is_active': true,
                'current_version': {
                  'version_number': 3,
                  'features': [
                    {
                      'feature_key': 'max_pos',
                      'name': 'نقاط البيع',
                      'feature_type': 'QUOTA',
                      'value': 5,
                      'unit': 'POS',
                      'aggregation': 'COUNT',
                      'reset_period': 'MONTH',
                    },
                  ],
                  'prices': [
                    {
                      'price_id': 13,
                      'unit_amount': '66000.00',
                      'unit_amount_minor': 6600000,
                      'billing_interval': 'MONTH',
                      'billing_interval_label': 'شهري',
                      'interval_count': 1,
                      'is_active': true,
                      'currency': {
                        'currency_id': 3,
                        'code': 'YER',
                        'name': 'الريال اليمني',
                        'decimal_places': 2,
                      },
                    },
                  ],
                },
              },
            ],
            'next_cursor': 'plans-next',
          }),
        );

        final page = await BillingRepositoryImpl(remote).getPlans(
          8,
          const BillingCollectionQueryEntity(perPage: 20, search: 'Growth'),
        );

        expect(page.items, hasLength(1));
        expect(page.items.single, isA<BillingPlanEntity>());
        expect(page.items.single.planId, 4);
        expect(page.items.single.versionNumber, 3);
        expect(page.items.single.features.single.featureKey, 'max_pos');
        expect(page.items.single.prices.single.priceId, 13);
        expect(page.items.single.prices.single.currency.code, 'YER');
        expect(page.nextCursor, 'plans-next');
        expect(remote.planQuery?.toQueryParameters(), {
          'per_page': 20,
          'search': 'Growth',
        });
      },
    );

    test(
      'maps subscription collection into typed subscription entities',
      () async {
        final remote = _BillingRemoteDataSource(
          subscriptionsResponse: _success({
            'data': [
              {
                'billing_subscription_id': 74,
                'billing_account_id': 8,
                'plan_id': 4,
                'price_id': 13,
                'status': 'TRIALING',
                'status_label': 'تجريبي',
                'plan': {'name': 'Growth', 'plan_key': 'growth'},
                'current_period_start': '2026-12-01',
                'current_period_end': '2027-01-01',
                'trial_end': '2026-12-15',
                'server_now': '2026-12-10T10:00:00Z',
                'cancel_at_period_end': false,
              },
            ],
            'next_cursor': 'subscriptions-next',
          }),
        );

        final page = await BillingRepositoryImpl(remote).getSubscriptions(
          8,
          const BillingCollectionQueryEntity(perPage: 25, status: 'TRIALING'),
        );

        expect(page.items, hasLength(1));
        expect(page.items.single, isA<BillingSubscriptionEntity>());
        expect(page.items.single.billingSubscriptionId, 74);
        expect(page.items.single.planName, 'Growth');
        expect(page.items.single.planKey, 'growth');
        expect(page.items.single.status, 'TRIALING');
        expect(page.nextCursor, 'subscriptions-next');
        expect(remote.subscriptionQuery?.toQueryParameters(), {
          'per_page': 25,
          'status': 'TRIALING',
        });
      },
    );

    test(
      'maps subscription details, trial policy, invoices and lifecycle events',
      () async {
        final remote = _BillingRemoteDataSource(
          subscriptionResponse: _success({
            'subscription': {
              'billing_subscription_id': 74,
              'billing_account_id': 8,
              'plan_id': 4,
              'price_id': 13,
              'status': 'TRIALING',
              'status_label': 'تجريبي',
              'plan': {'name': 'Growth', 'plan_key': 'growth'},
            },
            'trial_redemption': {
              'status': 'TRIALING',
              'redemption_scope': 'NETWORK',
              'policy_version': {
                'duration_value': 14,
                'duration_unit': 'DAY',
                'start_trigger': 'FIRST_ACTIVATION',
                'eligibility_mode': 'NEW_NETWORK',
                'requires_manual_approval': false,
                'end_behavior': 'CREATE_INVOICE',
                'entitlement_mode': 'RESTRICTED',
              },
              'adjustments': [
                {
                  'adjustment_type': 'EXTEND',
                  'previous_trial_end': '2026-12-15T00:00:00Z',
                  'new_trial_end': '2026-12-17T00:00:00Z',
                  'reason': 'Approved extension',
                  'occurred_at': '2026-12-09T10:00:00Z',
                },
              ],
            },
            'trial_policy_snapshot': {
              'duration_value': 14,
              'duration_unit': 'DAY',
              'start_trigger': 'FIRST_ACTIVATION',
              'eligibility_mode': 'NEW_NETWORK',
              'requires_manual_approval': false,
              'end_behavior': 'CREATE_INVOICE',
              'entitlement_mode': 'RESTRICTED',
              'redemption_scope': 'NETWORK',
              'entitlement_config': {
                'allowed_features': ['max_pos', 'max_members'],
              },
            },
            'trial_start': '2026-12-01T00:00:00Z',
            'trial_end': '2026-12-17T00:00:00Z',
            'trial_start_at': '2026-12-01T00:00:00Z',
            'trial_end_at': '2026-12-17T00:00:00Z',
            'server_now': '2026-12-10T10:00:00Z',
            'invoices': [
              {
                'invoice_id': 42,
                'invoice_number': 'INV-0042',
                'billing_account_id': 8,
                'billing_subscription_id': 74,
                'status': 'OPEN',
                'status_label': 'مستحقة',
                'currency': {
                  'currency_id': 3,
                  'code': 'YER',
                  'name': 'الريال اليمني',
                  'decimal_places': 2,
                },
                'total_minor': 6600000,
                'paid_minor': 0,
                'credited_minor': 0,
                'remaining_minor': 6600000,
                'remaining': '66000.00',
              },
            ],
            'events': {
              'data': [
                {
                  'event_id': 3,
                  'event_type': 'TRIAL_STARTED',
                  'event_type_label': 'بدء التجربة',
                  'to_status': 'TRIALING',
                  'occurred_at': '2026-12-01T00:00:00Z',
                },
              ],
              'next_cursor': 'events-next',
            },
          }),
        );

        final detail = await BillingRepositoryImpl(remote).getSubscription(74);

        expect(detail.subscription.billingSubscriptionId, 74);
        expect(detail.subscription.planName, 'Growth');
        expect(detail.trialPolicy?.durationValue, 14);
        expect(detail.trialPolicy?.allowedFeatures, ['max_pos', 'max_members']);
        expect(detail.trialPolicy?.awaitingFirstActivation, isFalse);
        expect(
          detail.trialPolicy?.adjustments.single.reason,
          'Approved extension',
        );
        expect(detail.invoices.single.invoiceId, 42);
        expect(detail.invoices.single.currency.code, 'YER');
        expect(detail.events.items.single.eventType, 'TRIAL_STARTED');
        expect(detail.events.nextCursor, 'events-next');
      },
    );

    test('maps usage and event pages using domain entities', () async {
      final remote = _BillingRemoteDataSource(
        usageResponse: _success({
          'data': [
            {
              'usage_aggregate_id': 91,
              'meter_key': 'max_pos',
              'meter_name': 'نقاط البيع',
              'meter': {
                'meter_key': 'max_pos',
                'name': 'نقاط البيع',
                'unit': 'POS',
                'aggregation': 'COUNT',
                'reset_period': 'MONTH',
              },
              'period_start': '2026-12-01',
              'period_end': '2027-01-01',
              'quantity': '4',
              'amount_minor': 0,
            },
          ],
        }),
        eventsResponse: _success({
          'data': [
            {
              'event_id': 7,
              'event_type': 'PAYMENT_SUCCEEDED',
              'from_status': 'PAST_DUE',
              'to_status': 'ACTIVE',
              'occurred_at': '2026-12-10T08:00:00Z',
            },
          ],
        }),
      );

      final repository = BillingRepositoryImpl(remote);
      final usage = await repository.getUsage(
        74,
        const BillingCollectionQueryEntity(perPage: 30),
      );
      final events = await repository.getSubscriptionEvents(
        74,
        const BillingCollectionQueryEntity(perPage: 30),
      );

      expect(usage.items.single, isA<BillingUsageAggregateEntity>());
      expect(usage.items.single.meterKey, 'max_pos');
      expect(usage.items.single.quantity, '4');
      expect(events.items.single, isA<BillingSubscriptionEventEntity>());
      expect(events.items.single.typedEventType.wireValue, 'PAYMENT_SUCCEEDED');
    });

    test('rejects malformed subscription collection envelopes', () async {
      final repository = BillingRepositoryImpl(
        _BillingRemoteDataSource(plansResponse: _success({'unexpected': true})),
      );

      await expectLater(
        repository.getPlans(8, const BillingCollectionQueryEntity()),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            'BILLING_PLANS_PAGE_INVALID',
          ),
        ),
      );
    });
  });
}

ApiResponse<Map<String, dynamic>> _success(Map<String, dynamic> data) =>
    ApiResponse<Map<String, dynamic>>(
      success: true,
      message: 'تم تحميل البيانات.',
      data: data,
    );

class _BillingRemoteDataSource implements BillingRemoteDataSource {
  _BillingRemoteDataSource({
    this.plansResponse,
    this.subscriptionsResponse,
    this.subscriptionResponse,
    this.eventsResponse,
    this.usageResponse,
  });

  final ApiResponse<Map<String, dynamic>>? plansResponse;
  final ApiResponse<Map<String, dynamic>>? subscriptionsResponse;
  final ApiResponse<Map<String, dynamic>>? subscriptionResponse;
  final ApiResponse<Map<String, dynamic>>? eventsResponse;
  final ApiResponse<Map<String, dynamic>>? usageResponse;

  BillingCollectionQueryModel? planQuery;
  BillingCollectionQueryModel? subscriptionQuery;

  @override
  Future<ApiResponse<Map<String, dynamic>>> getPlans(
    int accountId,
    BillingCollectionQueryModel query,
  ) async {
    planQuery = query;
    return plansResponse ?? _success({'data': <Object>[]});
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> getSubscriptions(
    int accountId,
    BillingCollectionQueryModel query,
  ) async {
    subscriptionQuery = query;
    return subscriptionsResponse ?? _success({'data': <Object>[]});
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> getSubscription(
    int subscriptionId,
  ) async =>
      subscriptionResponse ?? _success({'subscription': <String, dynamic>{}});

  @override
  Future<ApiResponse<Map<String, dynamic>>> getSubscriptionEvents(
    int subscriptionId,
    BillingCollectionQueryModel query,
  ) async => eventsResponse ?? _success({'data': <Object>[]});

  @override
  Future<ApiResponse<Map<String, dynamic>>> getUsage(
    int subscriptionId,
    BillingCollectionQueryModel query,
  ) async => usageResponse ?? _success({'data': <Object>[]});

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
