import 'package:netsales/features/billing/domain/entities/billing_currency_entity.dart';
import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
class GetBillingCurrenciesUseCase {
  const GetBillingCurrenciesUseCase(this._repository);
  final BillingRepository _repository;
  Future<List<BillingCurrencyEntity>> call() => _repository.getCurrencies();
}