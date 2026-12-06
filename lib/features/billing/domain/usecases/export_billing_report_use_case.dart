import 'dart:typed_data';
import 'package:netsales/features/billing/domain/entities/billing_payload.dart';
import 'package:netsales/features/billing/domain/repositories/billing_repository.dart';
class ExportBillingReportUseCase {
  const ExportBillingReportUseCase(this._repository);
  final BillingRepository _repository;
  Future<Uint8List> call(int networkId, String type, Map<String, dynamic> query) => _repository.exportBillingReport(networkId, type, query);
}