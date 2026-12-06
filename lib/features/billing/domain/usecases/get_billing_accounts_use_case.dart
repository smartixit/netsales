import 'package:netsales/features/billing/domain/entities/billing_account_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
class GetBillingAccountsUseCase {
  const GetBillingAccountsUseCase(this._repository);
  final BillingRepository _repository;
  Future<List<BillingAccountEntity>> call(int networkId) => _repository.getNetworkAccounts(networkId);
}