import 'package:netsales/features/billing/domain/entities/billing_collection_query_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_cursor_page_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_plan_entity.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';

class GetBillingPlansUseCase {
  const GetBillingPlansUseCase(this._repository);

  final BillingRepository _repository;

  Future<BillingCursorPageEntity<BillingPlanEntity>> call(
    int accountId,
    BillingCollectionQueryEntity query,
  ) => _repository.getPlans(accountId, query);
}
