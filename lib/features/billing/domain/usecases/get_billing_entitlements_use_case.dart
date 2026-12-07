import 'package:netsales/features/billing/domain/entities/billing_entitlements_entity.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';

class GetBillingEntitlementsUseCase {
  const GetBillingEntitlementsUseCase(this._repository);

  final BillingRepository _repository;

  Future<BillingEntitlementsEntity> call(int accountId) =>
      _repository.getEntitlements(accountId);
}
