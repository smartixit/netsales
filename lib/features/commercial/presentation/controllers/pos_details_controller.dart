import 'package:get/get.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/enums/app_workspace.dart';
import 'package:netsales/core/services/workspace_service.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/domain/usecases/delete_pos_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_pos_details_use_case.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/features/commercial/presentation/flows/commercial_entity_edit_flow.dart';
import 'package:netsales/features/workspace/presentation/controllers/pos_workspace_controller.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/dialogs/custom_dialog.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

class PosDetailsController extends GetxController {
  PosDetailsController(this._getDetails, this._deleteEntity);

  final GetPosDetailsUseCase _getDetails;
  final DeletePosUseCase _deleteEntity;

  final pos = Rxn<PosEntity>();
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final isDeleting = false.obs;

  int? posId;
  int _revision = 0;

  bool get canEdit => PermissionService.to.can(AppPermissions.posEdit);
  bool get canDelete => PermissionService.to.can(AppPermissions.posDelete);
  bool get canViewRelationships =>
      PermissionService.to.can(AppPermissions.posView);
  bool get canManageMembers =>
      PermissionService.to.can(AppPermissions.posMembersView);
  bool get canViewFinancials =>
      PermissionService.to.can(AppPermissions.posWalletsView);

  int? get _activeWalletNetworkId {
    if (WorkspaceService.to.activeWorkspace != AppWorkspace.pos ||
        !Get.isRegistered<PosWorkspaceController>()) {
      return null;
    }

    final workspace = Get.find<PosWorkspaceController>();
    final currentPosId = pos.value?.posId;
    if (currentPosId == null ||
        workspace.activePos.value?.posId != currentPosId) {
      return null;
    }
    return workspace.selectedNetworkLink.value?.networkId;
  }

  bool get canOpenWalletStatement =>
      canViewFinancials && _activeWalletNetworkId != null;

  @override
  void onInit() {
    super.onInit();
    posId = int.tryParse(Get.parameters['id'] ?? '');
    if (posId == null || posId! <= 0) {
      errorMessage.value = 'معرّف نقطة البيع غير صالح.';
      return;
    }
    load();
  }

  void copyReference() {
    final currentPos = pos.value;
    if (currentPos == null) return;
    UrlLauncherService.copyToClipboard(currentPos.displayReference);
  }

  void copyPhone() {
    final currentPos = pos.value;
    if (currentPos == null || !currentPos.hasPhoneNumber) return;
    UrlLauncherService.copyToClipboard(currentPos.displayPhone);
  }

  void copyEmail() {
    final currentPos = pos.value;
    if (currentPos == null || !currentPos.hasEmail) return;
    UrlLauncherService.copyToClipboard(currentPos.displayEmail);
  }

  Future<void> openRelationships() async {
    final currentPos = pos.value;
    if (currentPos == null || !canViewRelationships) return;
    await Get.toNamed<void>(
      AppRoutes.posEntityRelationships.replaceFirst(
        ':id',
        currentPos.posId.toString(),
      ),
    );
  }

  Future<void> openMembers() async {
    final currentPos = pos.value;
    if (currentPos == null || !canManageMembers) return;
    await Get.toNamed<void>(
      AppRoutes.posEntityMembers.replaceFirst(
        ':id',
        currentPos.posId.toString(),
      ),
    );
  }

  Future<void> openWalletStatement() async {
    final currentPos = pos.value;
    final networkId = _activeWalletNetworkId;
    if (currentPos == null || !canViewFinancials || networkId == null) return;

    await Get.toNamed<void>(
      AppRoutes.posWalletStatement,
      arguments: {'network_id': networkId, 'pos_id': currentPos.posId},
    );
  }

  Future<void> editEntity() async {
    final currentPos = pos.value;
    if (currentPos == null || !canEdit) return;

    final saved = await CommercialEntityEditFlow.openPos(currentPos);
    if (saved) await load();
  }

  Future<void> confirmDelete() async {
    final currentPos = pos.value;
    if (currentPos == null || !canDelete || isDeleting.value) return;

    await CustomDialog.showDanger(
      title: 'تأكيد حذف نقطة البيع',
      message: 'سيتم نقل الكيان إلى المحذوفات مؤقتاً. لن يتم حذف علاقاته أو سجلاته المالية من خلال هذا الإجراء.',
      confirmLabel: 'نقل إلى المحذوفات',
      onConfirm: () => deleteEntity(),
    );
  }

  Future<void> deleteEntity() async {
    final id = posId;
    if (id == null || !canDelete || isDeleting.value) return;

    try {
      isDeleting.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جاري نقل نقطة البيع إلى المحذوفات...',
      );
      final result = await _deleteEntity(id);
      await CustomAnimationOverlay.showSuccess(message: result.message);
      Get.back(result: true);
    } on AppException catch (error) {
      CustomSnackbar.show(
        type: SnackType.error,
        title: 'تعذر حذف نقطة البيع',
        message: error.message,
      );
    } catch (error) {
      CustomSnackbar.show(
        type: SnackType.error,
        title: 'خطأ غير متوقع',
        message: AppException.sanitizeMessage(error),
      );
    } finally {
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
      isDeleting.value = false;
    }
  }

  Future<void> load() async {
    final id = posId;
    if (id == null) return;

    final revision = ++_revision;
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _getDetails(id);
      if (isClosed || revision != _revision) return;
      pos.value = result;
    } catch (error) {
      if (!isClosed && revision == _revision) {
        errorMessage.value = AppException.sanitizeMessage(error);
      }
    } finally {
      if (!isClosed && revision == _revision) {
        isLoading.value = false;
      }
    }
  }
}
