import 'package:netsales/features/billing/domain/entities/billing_collection_query_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_cursor_page_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_usage_aggregate_entity.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';

class GetBillingUsageUseCase {
  const GetBillingUsageUseCase(this._repository);

  final BillingRepository _repository;

  Future<BillingCursorPageEntity<BillingUsageAggregateEntity>> call(
    int subscriptionId,
    BillingCollectionQueryEntity query,
  ) => _repository.getUsage(subscriptionId, query);
}
