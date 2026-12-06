import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/features/membership/domain/entities/membership_role_entity.dart';
import 'package:netsales/features/membership/domain/entities/membership_operation_result.dart';
import 'package:netsales/features/membership/domain/entities/workspace_member_entity.dart';

/// واجهة مستودع إدارة أعضاء مساحات العمل الموحد
abstract interface class MembershipRepository {
  // ── مساحة عمل الشبكة (Network Workspace) ──
  Future<PaginatedList<WorkspaceMemberEntity>> getNetworkMembers(
    int networkId, {
    String? search,
    String? status,
    String? cursor,
    int perPage = 20,
  });

  Future<List<MembershipRoleEntity>> getNetworkAssignableRoles(int networkId);

  Future<MembershipOperationResult> addNetworkMember({
    required int networkId,
    required String phoneNumber,
    required int roleId,
    String? status,
  });

  Future<MembershipOperationResult> updateNetworkMemberRole({
    required int networkId,
    required int userId,
    required int roleId,
    String? reason,
  });

  Future<MembershipOperationResult> updateNetworkMemberStatus({
    required int networkId,
    required int userId,
    required String status,
    String? reason,
  });

  Future<MembershipOperationResult> removeNetworkMember({
    required int networkId,
    required int userId,
    String? reason,
  });

  // ── مساحة عمل نقطة البيع (POS Workspace) ──
  Future<PaginatedList<WorkspaceMemberEntity>> getPosMembers(
    int posId, {
    String? search,
    String? status,
    String? cursor,
    int perPage = 20,
  });

  Future<List<MembershipRoleEntity>> getPosAssignableRoles(int posId);

  Future<MembershipOperationResult> addPosMember({
    required int posId,
    required String phoneNumber,
    required int roleId,
    String? status,
  });

  Future<MembershipOperationResult> updatePosMemberRole({
    required int posId,
    required int userId,
    required int roleId,
    String? reason,
  });

  Future<MembershipOperationResult> updatePosMemberStatus({
    required int posId,
    required int userId,
    required String status,
    String? reason,
  });

  Future<MembershipOperationResult> removePosMember({
    required int posId,
    required int userId,
    String? reason,
  });
}
