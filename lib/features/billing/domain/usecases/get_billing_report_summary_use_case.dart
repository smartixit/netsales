import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
class GetBillingReportSummaryUseCase {
  const GetBillingReportSummaryUseCase(this._repository);
  final BillingRepository _repository;
  Future<BillingPayload> call(int networkId, String type, Map<String, dynamic> query) => _repository.getBillingReportSummary(networkId, type, query);
}