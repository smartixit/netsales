import 'package:netsales/features/billing/domain/entities/billing_collection_query_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_cursor_page_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_event_entity.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';

class GetBillingSubscriptionEventsUseCase {
  const GetBillingSubscriptionEventsUseCase(this._repository);

  final BillingRepository _repository;

  Future<BillingCursorPageEntity<BillingSubscriptionEventEntity>> call(
    int subscriptionId,
    BillingCollectionQueryEntity query,
  ) => _repository.getSubscriptionEvents(subscriptionId, query);
}
