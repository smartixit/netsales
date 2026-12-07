import 'package:netsales/features/billing/domain/entities/billing_account_contact_input_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
class UpdateBillingAccountContactUseCase {
  const UpdateBillingAccountContactUseCase(this._repository);
  final BillingRepository _repository;
  Future<BillingPayload> call(int accountId, int contactId, BillingAccountContactInputEntity input) => _repository.updateContact(accountId, contactId, input);
}