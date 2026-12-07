import 'package:netsales/features/billing/domain/entities/billing_trial_eligibility_entity.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';

class GetBillingTrialEligibilityUseCase {
  const GetBillingTrialEligibilityUseCase(this._repository);

  final BillingRepository _repository;

  Future<BillingTrialEligibilityEntity> call(int accountId, int priceId) =>
      _repository.getTrialEligibility(accountId, priceId);
}
