import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
class CreateBillingAccountUseCase {
  const CreateBillingAccountUseCase(this._repository);
  final BillingRepository _repository;
  Future<BillingPayload> call(int networkId, int currencyId) => _repository.createNetworkAccount(networkId, currencyId);
}