import 'package:netsales/features/membership/domain/entities/membership_operation_result.dart';
import 'package:netsales/features/membership/domain/repositories/membership_repository.dart';

/// حالة استخدام تعديل حالة تفعيل عضو نقطة البيع
class UpdatePosMemberStatusUseCase {
  final MembershipRepository _repository;

  const UpdatePosMemberStatusUseCase(this._repository);

  Future<MembershipOperationResult> call({
    required int posId,
    required int userId,
    required String status,
    String? reason,
  }) {
    return _repository.updatePosMemberStatus(
      posId: posId,
      userId: userId,
      status: status,
      reason: reason,
    );
  }
}
