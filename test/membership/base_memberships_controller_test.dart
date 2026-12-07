import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/features/membership/domain/entities/membership_operation_result.dart';
import 'package:netsales/features/membership/domain/entities/membership_role_entity.dart';
import 'package:netsales/features/membership/domain/entities/workspace_member_entity.dart';
import 'package:netsales/features/membership/presentation/controllers/base_memberships_controller.dart';

void main() {
  test(
    'recalculates loaded-page summary after fetching another cursor page',
    () async {
      final controller = _FakeMembershipsController(
        pages: [
          PaginatedList<WorkspaceMemberEntity>(
            items: [_member(1, 'ACTIVE')],
            nextCursor: 'cursor-2',
          ),
          PaginatedList<WorkspaceMemberEntity>(
            items: [_member(2, 'SUSPENDED')],
          ),
        ],
      );
      addTearDown(controller.onClose);

      await controller.loadMembers();

      expect(controller.totalMembersCount, 1);
      expect(controller.activeMembersCount, 1);
      expect(controller.suspendedMembersCount, 0);
      expect(controller.hasServerSummary, isFalse);

      await controller.loadMoreMembers();

      expect(controller.totalMembersCount, 2);
      expect(controller.activeMembersCount, 1);
      expect(controller.suspendedMembersCount, 1);
      expect(controller.invitedMembersCount, 0);
      expect(controller.members.map((member) => member.id), [1, 2]);
    },
  );

  test(
    'does not replace server-authoritative summary with loaded-page counts',
    () async {
      final controller = _FakeMembershipsController(
        pages: [
          PaginatedList<WorkspaceMemberEntity>(
            items: [_member(1, 'ACTIVE')],
            nextCursor: 'cursor-2',
            meta: {
              'summary': {
                'total': 140,
                'active': 100,
                'suspended': 25,
                'invited': 15,
              },
            },
          ),
          PaginatedList<WorkspaceMemberEntity>(items: [_member(2, 'INVITED')]),
        ],
      );
      addTearDown(controller.onClose);

      await controller.loadMembers();
      await controller.loadMoreMembers();

      expect(controller.hasServerSummary, isTrue);
      expect(controller.totalMembersCount, 140);
      expect(controller.activeMembersCount, 100);
      expect(controller.suspendedMembersCount, 25);
      expect(controller.invitedMembersCount, 15);
      expect(controller.members, hasLength(2));
    },
  );

  test(
    'deduplicates overlapping cursor results before calculating loaded counts',
    () async {
      final controller = _FakeMembershipsController(
        pages: [
          PaginatedList<WorkspaceMemberEntity>(
            items: [_member(1, 'ACTIVE')],
            nextCursor: 'cursor-2',
          ),
          PaginatedList<WorkspaceMemberEntity>(
            items: [_member(1, 'SUSPENDED'), _member(2, 'INVITED')],
          ),
        ],
      );
      addTearDown(controller.onClose);

      await controller.loadMembers();
      await controller.loadMoreMembers();

      expect(controller.members, hasLength(2));
      expect(controller.totalMembersCount, 2);
      expect(controller.activeMembersCount, 1);
      expect(controller.suspendedMembersCount, 0);
      expect(controller.invitedMembersCount, 1);
    },
  );
}

WorkspaceMemberEntity _member(int id, String status) {
  return WorkspaceMemberEntity(
    id: id,
    tenantId: 7,
    userId: id + 100,
    roleId: 3,
    statusRaw: status,
    createdAt: '2026-11-20T10:30:00Z',
    role: const MembershipRoleEntity(
      roleId: 3,
      roleKey: 'NETWORK_USER',
      roleName: 'مشغل الشبكة',
      scope: 'NETWORK',
    ),
  );
}

class _FakeMembershipsController extends BaseMembershipsController {
  _FakeMembershipsController({required this.pages});

  final List<PaginatedList<WorkspaceMemberEntity>> pages;

  @override
  String get pageTitle => 'اختبار العضويات';

  @override
  String get pageSubtitle => 'اختبار وحدة العضويات';

  @override
  IconData get pageIcon => Icons.people;

  @override
  String get searchHint => 'بحث';

  @override
  bool get isNetworkView => true;

  @override
  bool get canViewMembers => true;

  @override
  bool get canAddMember => true;

  @override
  bool get canChangeMemberRole => true;

  @override
  bool get canChangeMemberStatus => true;

  @override
  bool get canRemoveMember => true;

  @override
  int? get resolvedTenantId => 7;

  @override
  Future<PaginatedList<WorkspaceMemberEntity>> fetchMembersPage(
    int tenantId, {
    required String? search,
    required String? status,
    required String? cursor,
    required int perPage,
  }) async {
    if (pages.isEmpty) throw StateError('No page was queued for this request.');
    return pages.removeAt(0);
  }

  @override
  Future<List<MembershipRoleEntity>> fetchAssignableRolesForTenant(
    int tenantId,
  ) async => [];

  @override
  Future<MembershipOperationResult> addMemberToTenant(
    int tenantId, {
    required String phoneNumber,
    required int roleId,
    String? status,
  }) async => const MembershipOperationResult(message: 'تمت الإضافة');

  @override
  Future<MembershipOperationResult> changeMemberRoleForTenant(
    int tenantId,
    WorkspaceMemberEntity member,
    int roleId,
    String? reason,
  ) async => const MembershipOperationResult(message: 'تم تحديث الدور');

  @override
  Future<MembershipOperationResult> changeMemberStatusForTenant(
    int tenantId,
    WorkspaceMemberEntity member,
    String status,
    String? reason,
  ) async => const MembershipOperationResult(message: 'تم تحديث الحالة');

  @override
  Future<MembershipOperationResult> removeMemberFromTenant(
    int tenantId,
    WorkspaceMemberEntity member,
    String? reason,
  ) async => const MembershipOperationResult(message: 'تمت الإزالة');
}
