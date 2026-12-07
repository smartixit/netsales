import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
class GetBillingPlansUseCase {
  const GetBillingPlansUseCase(this._repository);
  final BillingRepository _repository;
  Future<BillingPayload> call(int accountId, Map<String, dynamic> query) => _repository.getPlans(accountId, query);
}