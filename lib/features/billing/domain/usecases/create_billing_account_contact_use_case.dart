import 'package:netsales/features/billing/domain/entities/billing_account_contact_input_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
class CreateBillingAccountContactUseCase {
  const CreateBillingAccountContactUseCase(this._repository);
  final BillingRepository _repository;
  Future<BillingPayload> call(int accountId, BillingAccountContactInputEntity input) => _repository.createContact(accountId, input);
}