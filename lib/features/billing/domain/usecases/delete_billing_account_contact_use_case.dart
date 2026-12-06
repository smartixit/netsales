import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
class DeleteBillingAccountContactUseCase {
  const DeleteBillingAccountContactUseCase(this._repository);
  final BillingRepository _repository;
  Future<BillingPayload> call(int accountId, int contactId) => _repository.deleteContact(accountId, contactId);
}