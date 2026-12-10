import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';

class PurchaseBillingSubscriptionUseCase {
  const PurchaseBillingSubscriptionUseCase(this._repository);

  final BillingRepository _repository;

  Future<BillingPayload> call(int accountId, int priceId) =>
      _repository.purchase(accountId, priceId);
}
