import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/domain/usecases/get_pos_details_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/delete_pos_use_case.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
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
  bool get canEdit => PermissionService.to.can(AppPermissions.posEdit);
  int _revision = 0;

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

  bool get canDelete => PermissionService.to.can(AppPermissions.posDelete);
  bool get canViewRelationships =>
      PermissionService.to.can(AppPermissions.posView);
  bool get canManageMembers =>
      PermissionService.to.can(AppPermissions.posMembersView);

  Future<void> deleteEntity() async {
    final id = posId;
    if (id == null || !canDelete || isDeleting.value) return;
    try {
      isDeleting.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جاري نقل نقطة البيع إلى المحذوفات...',
      );
      await _deleteEntity(id);
      await CustomAnimationOverlay.showSuccess(
        message: 'تم نقل نقطة البيع إلى المحذوفات بنجاح.',
      );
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
      if (!isClosed && revision == _revision) isLoading.value = false;
    }
  }
}
