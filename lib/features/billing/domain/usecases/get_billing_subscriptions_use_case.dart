import 'package:netsales/features/billing/domain/entities/billing_collection_query_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_cursor_page_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_subscription_entity.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';

class GetBillingSubscriptionsUseCase {
  const GetBillingSubscriptionsUseCase(this._repository);

  final BillingRepository _repository;

  Future<BillingCursorPageEntity<BillingSubscriptionEntity>> call(
    int accountId,
    BillingCollectionQueryEntity query,
  ) => _repository.getSubscriptions(accountId, query);
}
