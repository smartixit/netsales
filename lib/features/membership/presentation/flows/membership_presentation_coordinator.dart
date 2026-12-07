import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/features/membership/domain/entities/workspace_member_entity.dart';
import 'package:netsales/features/membership/domain/entities/membership_operation_result.dart';
import 'package:netsales/features/membership/presentation/controllers/base_memberships_controller.dart';
import 'package:netsales/features/membership/presentation/flows/membership_sheet_lifecycle.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_action_dialogs.dart';
import 'package:netsales/features/membership/presentation/widgets/sheets/add_member_sheet.dart';
import 'package:netsales/features/membership/presentation/widgets/sheets/change_member_role_sheet.dart';
import 'package:netsales/features/membership/presentation/widgets/sheets/member_details_sheet.dart';
import 'package:netsales/features/membership/presentation/widgets/sheets/member_actions_sheet.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

/// تنسيق تدفقات العرض التفاعلية للعضويات دون تحميل Controllers مسؤولية بناء الواجهات.
class MembershipPresentationCoordinator {
  const MembershipPresentationCoordinator(this.controller);

  final BaseMembershipsController controller;

  void openMemberDetails(WorkspaceMemberEntity member) {
    CustomBottomSheet.show<void>(
      title: 'الملف التعريفي للعضو',
      subtitle: 'تفاصيل الحساب والصلاحيات وتاريخ الانضمام',
      leadingIcon: Icons.badge_outlined,
      child: MemberDetailsSheet(
        member: member,
        onClose: () => Get.back<void>(),
      ),
    );
  }

  void openAddMemberSheet() {
    if (!controller.canAddMember) return;
    if (controller.isLoadingRoles.value ||
        controller.assignableRoles.isEmpty ||
        controller.rolesErrorMessage.value != null) {
      CustomSnackbar.show(
        title: 'الأدوار غير متاحة',
        message:
            controller.rolesErrorMessage.value ??
            'تعذر تحميل الأدوار المتاحة. أعد المحاولة قبل إضافة عضو.',
        type: SnackType.warning,
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final phoneController = TextEditingController();
    final roleNotifier = ValueNotifier<int?>(
      controller.assignableRoles.isNotEmpty
          ? controller.assignableRoles.first.roleId
          : null,
    );
    final statusNotifier = ValueNotifier<String?>('ACTIVE');
    final isSubmitting = false.obs;
    final lifecycle = MembershipSheetLifecycle(
      disposers: [
        phoneController.dispose,
        roleNotifier.dispose,
        statusNotifier.dispose,
        isSubmitting.close,
      ],
    );

    final sheet = CustomBottomSheet.show<void>(
      title: 'إضافة عضو جديد',
      subtitle: 'أدخل رقم هاتف العضو المسجل وحدد الدور والصلاحيات',
      leadingIcon: Icons.person_add_alt_1_rounded,
      child: AddMemberSheet(
        assignableRoles: controller.assignableRoles,
        formKey: formKey,
        phoneController: phoneController,
        roleNotifier: roleNotifier,
        statusNotifier: statusNotifier,
        isSubmitting: isSubmitting,
        onSubmit: () {
          if (lifecycle.isClosed || isSubmitting.value) return;
          if (!controller.canAddMember ||
              formKey.currentState?.validate() != true) {
            return;
          }

          final roleId = roleNotifier.value;
          if (roleId == null) {
            CustomSnackbar.show(
              title: 'تنبيه',
              message: 'يرجى اختيار الدور الوظيفي للعضو.',
              type: SnackType.warning,
            );
            return;
          }

          final phoneNumber = phoneController.text.trim();
          final status = statusNotifier.value;
          isSubmitting.value = true;

          unawaited(
            lifecycle.run(() async {
              try {
                await _executeMutation(
                  loadingMessage: 'جارٍ إضافة العضو...',
                  errorTitle: 'فشلت إضافة العضو',
                  operation: () => controller.addMember(
                    phoneNumber: phoneNumber,
                    roleId: roleId,
                    status: status,
                  ),
                  onSuccess: () {
                    if (!lifecycle.isClosed) Get.back<void>();
                  },
                );
              } finally {
                isSubmitting.value = false;
              }
            }),
          );
        },
      ),
    );

    _closeLifecycleWhenSheetDismisses(sheet, lifecycle);
  }

  void openChangeRoleSheet(WorkspaceMemberEntity member) {
    if (!controller.canChangeMemberRole || member.isOwner) return;
    if (controller.isLoadingRoles.value ||
        controller.assignableRoles.isEmpty ||
        controller.rolesErrorMessage.value != null) {
      CustomSnackbar.show(
        title: 'الأدوار غير متاحة',
        message:
            controller.rolesErrorMessage.value ??
            'تعذر تحميل الأدوار المتاحة. أعد المحاولة قبل تغيير الدور.',
        type: SnackType.warning,
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final reasonController = TextEditingController();
    final roleNotifier = ValueNotifier<int?>(
      controller.assignableRoles.any((role) => role.roleId == member.roleId)
          ? member.roleId
          : (controller.assignableRoles.isNotEmpty
                ? controller.assignableRoles.first.roleId
                : null),
    );
    final isSubmitting = false.obs;
    final lifecycle = MembershipSheetLifecycle(
      disposers: [
        reasonController.dispose,
        roleNotifier.dispose,
        isSubmitting.close,
      ],
    );

    final sheet = CustomBottomSheet.show<void>(
      title: 'تعديل الدور الوظيفي',
      subtitle: 'ترقية أو تغيير صلاحيات ${member.displayFullName}',
      leadingIcon: Icons.manage_accounts_rounded,
      child: ChangeMemberRoleSheet(
        member: member,
        assignableRoles: controller.assignableRoles,
        formKey: formKey,
        reasonController: reasonController,
        roleNotifier: roleNotifier,
        isSubmitting: isSubmitting,
        onSubmit: () {
          if (lifecycle.isClosed || isSubmitting.value) return;
          if (!controller.canChangeMemberRole ||
              formKey.currentState?.validate() != true) {
            return;
          }

          final roleId = roleNotifier.value;
          if (roleId == null) {
            CustomSnackbar.show(
              title: 'تنبيه',
              message: 'يرجى اختيار الدور الجديد.',
              type: SnackType.warning,
            );
            return;
          }

          final reason = reasonController.text.trim();
          isSubmitting.value = true;

          unawaited(
            lifecycle.run(() async {
              try {
                await _executeMutation(
                  loadingMessage: 'جارٍ تحديث دور العضو...',
                  errorTitle: 'فشل تحديث الدور',
                  operation: () => controller.changeMemberRole(
                    member,
                    roleId,
                    reason.isEmpty ? null : reason,
                  ),
                  onSuccess: () {
                    if (!lifecycle.isClosed) Get.back<void>();
                  },
                );
              } finally {
                isSubmitting.value = false;
              }
            }),
          );
        },
      ),
    );

    _closeLifecycleWhenSheetDismisses(sheet, lifecycle);
  }

  Future<void> showMemberActions(WorkspaceMemberEntity member) async {
    final items = <CustomBottomSheetActionItem>[
      if (controller.canChangeMemberRole && !member.isOwner)
        CustomBottomSheetActionItem(
          title: 'تغيير الدور الوظيفي',
          icon: Icons.manage_accounts_outlined,
          onTap: () => openChangeRoleSheet(member),
        ),
      if (controller.canChangeMemberStatus && !member.isOwner)
        CustomBottomSheetActionItem(
          title: member.isActive ? 'تجميد العضوية' : 'تنشيط العضوية',
          icon: member.isActive
              ? Icons.pause_circle_outline_rounded
              : Icons.play_circle_outline_rounded,
          onTap: () => promptToggleMemberStatus(member),
        ),
      if (controller.canRemoveMember && !member.isOwner)
        CustomBottomSheetActionItem(
          title: 'إزالة العضو',
          icon: Icons.person_remove_outlined,
          isDestructive: true,
          onTap: () => promptRemoveMember(member),
        ),
    ];

    if (items.isEmpty) return;

    final selection = await CustomBottomSheet.show<MembershipActionSelection>(
      title: 'إجراءات العضو: ${member.displayFullName}',
      leadingIcon: Icons.badge_outlined,
      child: MemberActionsSheet(
        items: items,
        onSelect: (selected) =>
            Get.back<MembershipActionSelection>(result: selected),
      ),
    );

    if (selection == null) return;
    await selection.routeCompletion;
    selection.item.onTap();
  }

  void promptToggleMemberStatus(WorkspaceMemberEntity member) {
    if (!controller.canChangeMemberStatus || member.isOwner) return;
    final wasActive = member.isActive;
    final nextStatus = wasActive ? 'SUSPENDED' : 'ACTIVE';

    MembershipActionDialogs.showToggleStatusDialog(
      memberName: member.displayFullName,
      willSuspend: wasActive,
      onConfirm: (reason) async {
        await _executeMutation(
          loadingMessage: wasActive
              ? 'جارٍ إيقاف العضوية...'
              : 'جارٍ تفعيل العضوية...',
          errorTitle: 'فشل تعديل حالة العضوية',
          operation: () =>
              controller.changeMemberStatus(member, nextStatus, reason),
        );
      },
    );
  }

  void promptRemoveMember(WorkspaceMemberEntity member) {
    if (!controller.canRemoveMember || member.isOwner) return;

    MembershipActionDialogs.showRemoveMemberDialog(
      memberName: member.displayFullName,
      onConfirm: (reason) async {
        await _executeMutation(
          loadingMessage: 'جارٍ إنهاء عضوية ${member.displayFullName}...',
          errorTitle: 'فشل إنهاء العضوية',
          operation: () => controller.removeMember(member, reason),
        );
      },
    );
  }

  Future<void> _executeMutation({
    required String loadingMessage,
    required String errorTitle,
    required Future<MembershipOperationResult> Function() operation,
    VoidCallback? onSuccess,
  }) async {
    String? failureMessage;
    var failed = false;

    late MembershipOperationResult result;
    try {
      await CustomAnimationOverlay.showLoading(message: loadingMessage);
      result = await operation();
    } on AppException catch (error) {
      failureMessage = error.message;
      failed = true;
    } catch (error) {
      failureMessage = AppException.sanitizeMessage(error);
      failed = true;
    } finally {
      if (CustomAnimationOverlay.isShowing) {
        try {
          await CustomAnimationOverlay.hide();
        } catch (_) {
          // Do not mask the original mutation result with an overlay cleanup error.
        }
      }
    }

    if (failed) {
      CustomSnackbar.show(
        title: errorTitle,
        message: failureMessage ?? 'تعذر تنفيذ العملية.',
        type: SnackType.error,
      );
      return;
    }

    onSuccess?.call();
    try {
      if (result.message.trim().isNotEmpty) {
        await CustomAnimationOverlay.showSuccess(message: result.message);
      }
    } catch (_) {
      // The backend mutation already succeeded; animation failure must not
      // be reported as a failed business operation.
    }
  }

  void _closeLifecycleWhenSheetDismisses(
    Future<dynamic> sheet,
    MembershipSheetLifecycle lifecycle,
  ) {
    unawaited(
      sheet.then<void>(
        (_) => lifecycle.close(),
        onError: (Object error, StackTrace stackTrace) {
          lifecycle.close();
        },
      ),
    );
  }
}
