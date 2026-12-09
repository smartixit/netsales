import 'package:netsales/features/commercial/domain/entities/commercial_entity_operation_result.dart';
import 'package:netsales/features/commercial/domain/repositories/commercial_repository.dart';

class DeleteNetworkUseCase {
  const DeleteNetworkUseCase(this._repository);
  final CommercialRepository _repository;

  Future<CommercialEntityOperationResult> call(int networkId) =>
      _repository.deleteNetwork(networkId);
}
