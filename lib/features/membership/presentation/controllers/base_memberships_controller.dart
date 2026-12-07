import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/enums/role_key.dart';
import 'package:netsales/core/enums/role_scope.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/features/membership/domain/entities/membership_role_entity.dart';
import 'package:netsales/features/membership/domain/entities/membership_operation_result.dart';
import 'package:netsales/features/membership/domain/entities/workspace_member_entity.dart';

/// سلوك مشترك موحد لإدارة العضويات؛ تختلف الشبكة ونقطة البيع فقط في بوابات UseCases.
abstract class BaseMembershipsController extends GetxController {
  static const int pageSize = 20;
  String get pageTitle;
  String get pageSubtitle;
  IconData get pageIcon;
  String get searchHint;
  bool get isNetworkView;
  bool get canViewMembers;
  bool get canAddMember;
  bool get canChangeMemberRole;
  bool get canChangeMemberStatus;
  bool get canRemoveMember;
  int? get resolvedTenantId;

  Future<PaginatedList<WorkspaceMemberEntity>> fetchMembersPage(
    int tenantId, {
    required String? search,
    required String? status,
    required String? cursor,
    required int perPage,
  });
  Future<List<MembershipRoleEntity>> fetchAssignableRolesForTenant(
    int tenantId,
  );
  Future<MembershipOperationResult> addMemberToTenant(
    int tenantId, {
    required String phoneNumber,
    required int roleId,
    String? status,
  });
  Future<MembershipOperationResult> changeMemberRoleForTenant(
    int tenantId,
    WorkspaceMemberEntity member,
    int roleId,
    String? reason,
  );
  Future<MembershipOperationResult> changeMemberStatusForTenant(
    int tenantId,
    WorkspaceMemberEntity member,
    String status,
    String? reason,
  );
  Future<MembershipOperationResult> removeMemberFromTenant(
    int tenantId,
    WorkspaceMemberEntity member,
    String? reason,
  );

  final RxList<WorkspaceMemberEntity> members = <WorkspaceMemberEntity>[].obs;
  final RxList<MembershipRoleEntity> assignableRoles =
      <MembershipRoleEntity>[].obs;
  final RxBool isLoadingRoles = false.obs;
  final RxnString rolesErrorMessage = RxnString();
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString refreshErrorMessage = RxnString();
  final RxnString loadMoreError = RxnString();
  final RxnString statusFilter = RxnString();
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();
  final RxnString _nextCursor = RxnString();

  Worker? _searchWorker;
  int _listRevision = 0;
  int _rolesRevision = 0;
  String? _lastRequestedSearch;
  String? _lastRequestedStatus;
  int? _lastRequestedTenantId;
  int? _lastRolesTenantId;
  int _totalMembersCount = 0;
  int _activeMembersCount = 0;
  int _suspendedMembersCount = 0;
  int _invitedMembersCount = 0;
  bool _hasServerSummary = false;

  bool get hasMore => _nextCursor.value?.isNotEmpty == true;
  int get totalMembersCount => _totalMembersCount;
  int get activeMembersCount => _activeMembersCount;
  int get suspendedMembersCount => _suspendedMembersCount;
  int get invitedMembersCount => _invitedMembersCount;
  bool get hasServerSummary => _hasServerSummary;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(_syncSearchQuery);
    _startSearchDebounce();
    unawaited(loadInitialData());
  }

  @override
  void onClose() {
    _listRevision++;
    _rolesRevision++;
    _searchWorker?.dispose();
    searchController.removeListener(_syncSearchQuery);
    searchController.dispose();
    super.onClose();
  }

  Future<void> loadInitialData() => refreshMembers();

  Future<void> refreshMembers() async {
    await Future.wait([loadMembers(), loadAssignableRoles()]);
  }

  Future<void> loadMembers() async {
    final revision = ++_listRevision;
    final tenantId = resolvedTenantId;
    if (tenantId == null) {
      members.clear();
      _nextCursor.value = null;
      _resetSummary();
      isLoading.value = false;
      isLoadingMore.value = false;
      loadMoreError.value = null;
      errorMessage.value =
          'لم يتم تحديد ${isNetworkView ? 'شبكة' : 'نقطة بيع'} نشطة لعرض أعضائها.';
      return;
    }

    final search = searchQuery.value.trim().isEmpty
        ? null
        : searchQuery.value.trim();
    final status = statusFilter.value;
    final queryChanged =
        _lastRequestedSearch != search ||
        _lastRequestedStatus != status ||
        _lastRequestedTenantId != tenantId;

    isLoading.value = true;
    errorMessage.value = null;
    refreshErrorMessage.value = null;
    loadMoreError.value = null;
    isLoadingMore.value = false;
    if (queryChanged) {
      members.clear();
      _nextCursor.value = null;
      _resetSummary();
    }
    _lastRequestedSearch = search;
    _lastRequestedStatus = status;
    _lastRequestedTenantId = tenantId;

    try {
      final page = await fetchMembersPage(
        tenantId,
        search: search,
        status: status,
        cursor: null,
        perPage: pageSize,
      );
      if (revision != _listRevision ||
          tenantId != resolvedTenantId ||
          search != _currentSearchQuery ||
          status != statusFilter.value) {
        return;
      }
      members.assignAll(page.items);
      _nextCursor.value = page.nextCursor;
      _applySummary(page);
    } catch (error) {
      if (revision != _listRevision ||
          tenantId != resolvedTenantId ||
          search != _currentSearchQuery ||
          status != statusFilter.value) {
        return;
      }
      final message = error is AppException
          ? error.message
          : AppException.sanitizeMessage(error);
      if (members.isEmpty) {
        errorMessage.value = message;
      } else {
        refreshErrorMessage.value = message;
      }
    } finally {
      if (revision == _listRevision) isLoading.value = false;
    }
  }

  Future<void> loadMoreMembers() async {
    final tenantId = resolvedTenantId;
    final cursor = _nextCursor.value;
    final search = _currentSearchQuery;
    final status = statusFilter.value;
    if (tenantId == null ||
        cursor == null ||
        cursor.isEmpty ||
        isLoading.value ||
        isLoadingMore.value ||
        _lastRequestedSearch != search ||
        _lastRequestedStatus != status) {
      return;
    }
    final revision = _listRevision;
    isLoadingMore.value = true;
    loadMoreError.value = null;
    try {
      final page = await fetchMembersPage(
        tenantId,
        search: search,
        status: status,
        cursor: cursor,
        perPage: pageSize,
      );
      if (revision != _listRevision ||
          tenantId != resolvedTenantId ||
          search != _currentSearchQuery ||
          status != statusFilter.value) {
        return;
      }
      final knownIds = members.map((member) => member.id).toSet();
      members.addAll(page.items.where((member) => knownIds.add(member.id)));
      if (!_hasServerSummary) _applyLoadedMembersSummary();
      _nextCursor.value = page.nextCursor == cursor ? null : page.nextCursor;
    } catch (error) {
      if (revision == _listRevision &&
          search == _currentSearchQuery &&
          status == statusFilter.value) {
        loadMoreError.value = error is AppException
            ? error.message
            : AppException.sanitizeMessage(error);
      }
    } finally {
      if (revision == _listRevision) isLoadingMore.value = false;
    }
  }

  Future<void> loadAssignableRoles() async {
    final tenantId = resolvedTenantId;
    if (tenantId == null) {
      assignableRoles.clear();
      _lastRolesTenantId = null;
      rolesErrorMessage.value = 'تعذر تحديد الكيان لتحميل الأدوار المتاحة.';
      isLoadingRoles.value = false;
      return;
    }
    final revision = ++_rolesRevision;
    if (_lastRolesTenantId != tenantId) {
      assignableRoles.clear();
      _lastRolesTenantId = tenantId;
    }
    isLoadingRoles.value = true;
    rolesErrorMessage.value = null;
    try {
      final roles = await fetchAssignableRolesForTenant(tenantId);
      if (revision != _rolesRevision || tenantId != resolvedTenantId) return;
      final scope = isNetworkView ? RoleScope.network : RoleScope.pos;
      final allowed = isNetworkView
          ? {RoleKey.networkUser, RoleKey.networkAccountant}
          : {RoleKey.posUser, RoleKey.posAccountant};
      assignableRoles.assignAll(
        roles.where(
          (role) =>
              role.typedScope == scope && allowed.contains(role.typedRoleKey),
        ),
      );
      if (assignableRoles.isEmpty) {
        rolesErrorMessage.value = 'لا توجد أدوار متاحة للإسناد في هذا الكيان.';
      }
    } catch (error) {
      if (revision == _rolesRevision && tenantId == resolvedTenantId) {
        rolesErrorMessage.value = error is AppException
            ? error.message
            : AppException.sanitizeMessage(error);
      }
    } finally {
      if (revision == _rolesRevision) isLoadingRoles.value = false;
    }
  }

  void setStatusFilter(String? status) {
    if (statusFilter.value == status) return;
    _searchWorker?.dispose();
    statusFilter.value = status;
    _startSearchDebounce();
    unawaited(loadMembers());
  }

  void resetFilters() {
    _searchWorker?.dispose();
    statusFilter.value = null;
    searchController.clear();
    searchQuery.value = '';
    _startSearchDebounce();
    unawaited(loadMembers());
  }

  Future<MembershipOperationResult> addMember({
    required String phoneNumber,
    required int roleId,
    String? status,
  }) async {
    if (!canAddMember) {
      throw AppException(
        'لا تملك صلاحية إضافة أعضاء إلى ${isNetworkView ? 'الشبكة' : 'نقطة البيع'}.',
      );
    }
    final result = await addMemberToTenant(
      _requireTenantId(),
      phoneNumber: phoneNumber,
      roleId: roleId,
      status: status,
    );
    await loadMembers();
    return result;
  }

  Future<MembershipOperationResult> changeMemberRole(
    WorkspaceMemberEntity member,
    int roleId,
    String? reason,
  ) async {
    if (!canChangeMemberRole || member.isOwner) {
      throw const AppException('لا تملك صلاحية تغيير دور هذا العضو.');
    }
    final result = await changeMemberRoleForTenant(
      _requireTenantId(),
      member,
      roleId,
      reason,
    );
    await loadMembers();
    return result;
  }

  Future<MembershipOperationResult> changeMemberStatus(
    WorkspaceMemberEntity member,
    String status,
    String? reason,
  ) async {
    if (!canChangeMemberStatus || member.isOwner) {
      throw const AppException('لا تملك صلاحية تغيير حالة هذا العضو.');
    }
    final result = await changeMemberStatusForTenant(
      _requireTenantId(),
      member,
      status,
      reason,
    );
    await loadMembers();
    return result;
  }

  Future<MembershipOperationResult> removeMember(
    WorkspaceMemberEntity member,
    String? reason,
  ) async {
    if (!canRemoveMember || member.isOwner) {
      throw const AppException('لا تملك صلاحية إنهاء عضوية هذا العضو.');
    }
    final result = await removeMemberFromTenant(
      _requireTenantId(),
      member,
      reason,
    );
    await loadMembers();
    return result;
  }

  int _requireTenantId() {
    final tenantId = resolvedTenantId;
    if (tenantId == null) {
      throw AppException(
        'تعذر تحديد ${isNetworkView ? 'الشبكة' : 'نقطة البيع'} النشطة.',
      );
    }
    return tenantId;
  }

  void _startSearchDebounce() {
    _searchWorker = debounce(
      searchQuery,
      (_) => unawaited(loadMembers()),
      time: const Duration(milliseconds: 350),
    );
  }

  String? get _currentSearchQuery =>
      searchQuery.value.trim().isEmpty ? null : searchQuery.value.trim();

  void _syncSearchQuery() {
    final nextQuery = searchController.text;
    if (searchQuery.value == nextQuery) return;
    searchQuery.value = nextQuery;
    _nextCursor.value = null;
  }

  void _applySummary(PaginatedList<WorkspaceMemberEntity> page) {
    final summary = page.meta?['summary'];
    if (summary is Map &&
        [
          'total',
          'active',
          'suspended',
          'invited',
        ].every((key) => summary[key] is num)) {
      _hasServerSummary = true;
      _totalMembersCount = _readCount(summary['total']);
      _activeMembersCount = _readCount(summary['active']);
      _suspendedMembersCount = _readCount(summary['suspended']);
      _invitedMembersCount = _readCount(summary['invited']);
      return;
    }
    _applyLoadedMembersSummary();
  }

  void _applyLoadedMembersSummary() {
    _hasServerSummary = false;
    _totalMembersCount = members.length;
    _activeMembersCount = members.where((member) => member.isActive).length;
    _suspendedMembersCount = members
        .where((member) => member.isSuspended)
        .length;
    _invitedMembersCount = members.where((member) => member.isInvited).length;
  }

  int _readCount(dynamic value) => value is num ? value.toInt() : 0;

  void _resetSummary() {
    _hasServerSummary = false;
    _totalMembersCount = 0;
    _activeMembersCount = 0;
    _suspendedMembersCount = 0;
    _invitedMembersCount = 0;
  }
}
