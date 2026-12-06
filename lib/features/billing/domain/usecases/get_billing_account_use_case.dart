import 'package:netsales/features/billing/domain/entities/billing_account_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
class GetBillingAccountUseCase {
  const GetBillingAccountUseCase(this._repository);
  final BillingRepository _repository;
  Future<BillingAccountEntity> call(int accountId) => _repository.getAccount(accountId);
}