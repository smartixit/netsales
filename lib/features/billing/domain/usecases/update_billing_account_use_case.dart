import 'package:netsales/features/billing/domain/entities/billing_account_update_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
class UpdateBillingAccountUseCase {
  const UpdateBillingAccountUseCase(this._repository);
  final BillingRepository _repository;
  Future<BillingPayload> call(int accountId, BillingAccountUpdateEntity input) => _repository.updateAccount(accountId, input);
}