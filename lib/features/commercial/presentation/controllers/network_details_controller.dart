import 'package:get/get.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/usecases/delete_network_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/get_network_details_use_case.dart';
import 'package:netsales/features/commercial/presentation/flows/commercial_entity_edit_flow.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/dialogs/custom_dialog.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

class NetworkDetailsController extends GetxController {
  NetworkDetailsController(this._getDetails, this._deleteEntity);

  final GetNetworkDetailsUseCase _getDetails;
  final DeleteNetworkUseCase _deleteEntity;

  final network = Rxn<NetworkEntity>();
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final isDeleting = false.obs;

  int? networkId;
  int _revision = 0;

  // Keep the UI in sync with TenantPermissionService::allowsNetwork:
  // mutating network capabilities are granted only while the network is ACTIVE.
  bool get canEdit =>
      network.value?.isActive == true &&
      PermissionService.to.can(AppPermissions.networksEdit);
  bool get canDelete =>
      network.value?.isActive == true &&
      PermissionService.to.can(AppPermissions.networksDelete);
  bool get canViewRelationships =>
      PermissionService.to.can(AppPermissions.networksView);
  bool get canManageMembers =>
      PermissionService.to.can(AppPermissions.networkMembersView);
  bool get canViewFinancials =>
      PermissionService.to.can(AppPermissions.networkWalletsView);

  @override
  void onInit() {
    super.onInit();
    networkId = int.tryParse(Get.parameters['id'] ?? '');
    if (networkId == null || networkId! <= 0) {
      errorMessage.value = 'معرّف الشبكة غير صالح.';
      return;
    }
    load();
  }

  void copyReference() {
    final currentNetwork = network.value;
    if (currentNetwork == null) return;
    UrlLauncherService.copyToClipboard(currentNetwork.displayReference);
  }

  void copyPhone() {
    final currentNetwork = network.value;
    if (currentNetwork == null || !currentNetwork.hasPhoneNumber) return;
    UrlLauncherService.copyToClipboard(currentNetwork.displayPhone);
  }

  void copyEmail() {
    final currentNetwork = network.value;
    if (currentNetwork == null || !currentNetwork.hasEmail) return;
    UrlLauncherService.copyToClipboard(currentNetwork.displayEmail);
  }

  Future<void> openWalletStatement() async {
    final currentNetwork = network.value;
    if (currentNetwork == null || !canViewFinancials) return;
    await Get.toNamed<void>(
      AppRoutes.networkWalletStatement,
      arguments: {'network_id': currentNetwork.networkId},
    );
  }

  Future<void> openRelationships() async {
    final currentNetwork = network.value;
    if (currentNetwork == null || !canViewRelationships) return;
    await Get.toNamed<void>(
      AppRoutes.networkEntityRelationships.replaceFirst(
        ':id',
        currentNetwork.networkId.toString(),
      ),
    );
  }

  Future<void> openMembers() async {
    final currentNetwork = network.value;
    if (currentNetwork == null || !canManageMembers) return;
    await Get.toNamed<void>(
      AppRoutes.networkEntityMembers.replaceFirst(
        ':id',
        currentNetwork.networkId.toString(),
      ),
    );
  }

  Future<void> editEntity() async {
    final currentNetwork = network.value;
    if (currentNetwork == null || !canEdit) return;

    final saved = await CommercialEntityEditFlow.openNetwork(currentNetwork);
    if (saved) await load();
  }

  Future<void> confirmDelete() async {
    final currentNetwork = network.value;
    if (currentNetwork == null || !canDelete || isDeleting.value) return;

    await CustomDialog.showDanger(
      title: 'تأكيد حذف الشبكة',
      message: 'سيتم نقل الكيان إلى المحذوفات مؤقتاً. لن يتم حذف علاقاته أو سجلاته المالية من خلال هذا الإجراء.',
      confirmLabel: 'نقل إلى المحذوفات',
      onConfirm: () => deleteEntity(),
    );
  }

  Future<void> deleteEntity() async {
    final id = networkId;
    if (id == null || !canDelete || isDeleting.value) return;

    try {
      isDeleting.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جاري نقل الشبكة إلى المحذوفات...',
      );
      final result = await _deleteEntity(id);
      await CustomAnimationOverlay.showSuccess(message: result.message);
      Get.back(result: true);
    } on AppException catch (error) {
      CustomSnackbar.show(
        type: SnackType.error,
        title: 'تعذر حذف الشبكة',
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
    final id = networkId;
    if (id == null) return;

    final revision = ++_revision;
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _getDetails(id);
      if (isClosed || revision != _revision) return;
      network.value = result;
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
