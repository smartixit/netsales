import 'package:netsales/features/commercial/domain/entities/commercial_entity_operation_result.dart';
import 'package:netsales/features/commercial/domain/repositories/commercial_repository.dart';

class DeletePosUseCase {
  const DeletePosUseCase(this._repository);
  final CommercialRepository _repository;

  Future<CommercialEntityOperationResult> call(int posId) =>
      _repository.deletePos(posId);
}
