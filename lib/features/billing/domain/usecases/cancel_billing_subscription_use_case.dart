import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';

class CancelBillingSubscriptionUseCase {
  const CancelBillingSubscriptionUseCase(this._repository);

  final BillingRepository _repository;

  Future<BillingPayload> call(int subscriptionId, bool atPeriodEnd) =>
      _repository.cancelSubscription(subscriptionId, atPeriodEnd);
}
