import 'package:netsales/features/membership/domain/entities/membership_operation_result.dart';
import 'package:netsales/features/membership/domain/repositories/membership_repository.dart';

/// حالة استخدام إزالة وإنهاء عضوية مستخدم من نقطة البيع
class RemovePosMemberUseCase {
  final MembershipRepository _repository;

  const RemovePosMemberUseCase(this._repository);

  Future<MembershipOperationResult> call({required int posId, required int userId, String? reason}) {
    return _repository.removePosMember(
      posId: posId,
      userId: userId,
      reason: reason,
    );
  }
}
