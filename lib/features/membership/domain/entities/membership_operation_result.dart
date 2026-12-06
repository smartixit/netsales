import 'package:netsales/features/membership/domain/entities/workspace_member_entity.dart';

/// Result of a membership mutation, preserving the backend's message verbatim.
class MembershipOperationResult {
  const MembershipOperationResult({required this.message, this.member});

  final String message;
  final WorkspaceMemberEntity? member;
}
