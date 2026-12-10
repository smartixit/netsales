import 'package:netsales/features/billing/domain/entities/billing_subscription_details_entity.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';

class GetBillingSubscriptionDetailsUseCase {
  const GetBillingSubscriptionDetailsUseCase(this._repository);

  final BillingRepository _repository;

  Future<BillingSubscriptionDetailsEntity> call(int subscriptionId) =>
      _repository.getSubscription(subscriptionId);
}
