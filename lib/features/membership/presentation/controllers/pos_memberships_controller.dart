import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/core/enums/role_scope.dart';
import 'package:netsales/core/services/workspace_service.dart';
import 'package:netsales/features/membership/domain/entities/membership_role_entity.dart';
import 'package:netsales/features/membership/domain/entities/membership_operation_result.dart';
import 'package:netsales/features/membership/domain/entities/workspace_member_entity.dart';
import 'package:netsales/features/membership/domain/usecases/add_pos_member_use_case.dart';
import 'package:netsales/features/membership/domain/usecases/get_pos_assignable_roles_use_case.dart';
import 'package:netsales/features/membership/domain/usecases/get_pos_members_use_case.dart';
import 'package:netsales/features/membership/domain/usecases/remove_pos_member_use_case.dart';
import 'package:netsales/features/membership/domain/usecases/update_pos_member_role_use_case.dart';
import 'package:netsales/features/membership/domain/usecases/update_pos_member_status_use_case.dart';
import 'package:netsales/features/membership/presentation/controllers/base_memberships_controller.dart';

class PosMembershipsController extends BaseMembershipsController {
  PosMembershipsController({
    required this.getPosMembersUseCase,
    required this.getPosAssignableRolesUseCase,
    required this.addPosMemberUseCase,
    required this.updatePosMemberRoleUseCase,
    required this.updatePosMemberStatusUseCase,
    required this.removePosMemberUseCase,
    this.initialPosId,
  });

  final GetPosMembersUseCase getPosMembersUseCase;
  final GetPosAssignableRolesUseCase getPosAssignableRolesUseCase;
  final AddPosMemberUseCase addPosMemberUseCase;
  final UpdatePosMemberRoleUseCase updatePosMemberRoleUseCase;
  final UpdatePosMemberStatusUseCase updatePosMemberStatusUseCase;
  final RemovePosMemberUseCase removePosMemberUseCase;
  final int? initialPosId;

  @override
  String get pageTitle => 'إدارة طاقم نقطة البيع';
  @override
  String get pageSubtitle => 'إدارة صلاحيات العاملين وعضويات نقطة البيع.';
  @override
  IconData get pageIcon => Icons.storefront_rounded;
  @override
  bool get isNetworkView => false;
  @override
  bool get canViewMembers => WorkspaceService.to.hasPermissionForTenant(
    RoleScope.pos,
    resolvedTenantId ?? 0,
    AppPermissions.posMembersView,
  );
  @override
  bool get canAddMember => WorkspaceService.to.hasPermissionForTenant(
    RoleScope.pos,
    resolvedTenantId ?? 0,
    AppPermissions.posMembersCreate,
  );
  @override
  bool get canChangeMemberRole => WorkspaceService.to.hasPermissionForTenant(
    RoleScope.pos,
    resolvedTenantId ?? 0,
    AppPermissions.posMembersChangeRole,
  );
  @override
  bool get canChangeMemberStatus => WorkspaceService.to.hasPermissionForTenant(
    RoleScope.pos,
    resolvedTenantId ?? 0,
    AppPermissions.posMembersChangeStatus,
  );
  @override
  bool get canRemoveMember => WorkspaceService.to.hasPermissionForTenant(
    RoleScope.pos,
    resolvedTenantId ?? 0,
    AppPermissions.posMembersDelete,
  );
  @override
  String get searchHint => 'بحث باسم العضو، رقم الهاتف، أو المعرف...';
  @override
  int? get resolvedTenantId =>
      initialPosId ?? WorkspaceService.to.savedActivePosId;

  @override
  Future<PaginatedList<WorkspaceMemberEntity>> fetchMembersPage(
    int tenantId, {
    required String? search,
    required String? status,
    required String? cursor,
    required int perPage,
  }) => getPosMembersUseCase(
    tenantId,
    search: search,
    status: status,
    cursor: cursor,
    perPage: perPage,
  );

  @override
  Future<List<MembershipRoleEntity>> fetchAssignableRolesForTenant(
    int tenantId,
  ) => getPosAssignableRolesUseCase(tenantId);

  @override
  Future<MembershipOperationResult> addMemberToTenant(
    int tenantId, {
    required String phoneNumber,
    required int roleId,
    String? status,
  }) async {
    return addPosMemberUseCase(
      posId: tenantId,
      phoneNumber: phoneNumber,
      roleId: roleId,
      status: status,
    );
  }

  @override
  Future<MembershipOperationResult> changeMemberRoleForTenant(
    int tenantId,
    WorkspaceMemberEntity member,
    int roleId,
    String? reason,
  ) async {
    return updatePosMemberRoleUseCase(
      posId: tenantId,
      userId: member.userId,
      roleId: roleId,
      reason: reason,
    );
  }

  @override
  Future<MembershipOperationResult> changeMemberStatusForTenant(
    int tenantId,
    WorkspaceMemberEntity member,
    String status,
    String? reason,
  ) async {
    return updatePosMemberStatusUseCase(
      posId: tenantId,
      userId: member.userId,
      status: status,
      reason: reason,
    );
  }

  @override
  Future<MembershipOperationResult> removeMemberFromTenant(
    int tenantId,
    WorkspaceMemberEntity member,
    String? reason,
  ) async {
    return removePosMemberUseCase(
      posId: tenantId,
      userId: member.userId,
      reason: reason,
    );
  }
}
