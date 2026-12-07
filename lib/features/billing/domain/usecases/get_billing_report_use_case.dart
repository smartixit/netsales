import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
class GetBillingReportUseCase {
  const GetBillingReportUseCase(this._repository);
  final BillingRepository _repository;
  Future<BillingPayload> call(int networkId, String type, Map<String, dynamic> query) => _repository.getBillingReport(networkId, type, query);
}