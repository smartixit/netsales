import 'package:netsales/features/membership/domain/entities/membership_operation_result.dart';
import 'package:netsales/features/membership/domain/repositories/membership_repository.dart';

/// حالة استخدام إضافة عضو جديد للشبكة
class AddNetworkMemberUseCase {
  final MembershipRepository _repository;

  const AddNetworkMemberUseCase(this._repository);

  Future<MembershipOperationResult> call({
    required int networkId,
    required String phoneNumber,
    required int roleId,
    String? status,
  }) {
    return _repository.addNetworkMember(
      networkId: networkId,
      phoneNumber: phoneNumber,
      roleId: roleId,
      status: status,
    );
  }
}
