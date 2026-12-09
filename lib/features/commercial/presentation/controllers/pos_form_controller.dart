import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/features/auth/domain/entities/directorate_entity.dart';
import 'package:netsales/features/auth/domain/entities/governorate_entity.dart';
import 'package:netsales/features/auth/domain/usecases/get_directorates_use_case.dart';
import 'package:netsales/features/auth/domain/usecases/get_governorates_use_case.dart';
import 'package:netsales/features/auth/presentation/controllers/administrative_location_state.dart';
import 'package:netsales/features/commercial/domain/usecases/create_pos_use_case.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/domain/usecases/get_pos_details_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/update_pos_use_case.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

class PosFormController extends GetxController {
  PosFormController({
    required this.getGovernorates,
    required this.getDirectorates,
    required this.createPos,
    required this.updatePos,
    required this.getPosDetails,
  }) : locationState = AdministrativeLocationState(
         getGovernorates: getGovernorates,
         getDirectorates: getDirectorates,
       );

  final GetGovernoratesUseCase getGovernorates;
  final GetDirectoratesUseCase getDirectorates;
  final CreatePosUseCase createPos;
  final UpdatePosUseCase updatePos;
  final GetPosDetailsUseCase getPosDetails;

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final addressController = TextEditingController();
  final logo = ValueNotifier<File?>(null);
  final isLogoRemovalRequested = false.obs;
  final AdministrativeLocationState locationState;
  final isLoading = false.obs;
  final isSaving = false.obs;

  RxList<GovernorateEntity> get governorates => locationState.governorates;
  RxList<DirectorateEntity> get directorates => locationState.directorates;
  Rxn<GovernorateEntity> get selectedGovernorate =>
      locationState.selectedGovernorate;
  Rxn<DirectorateEntity> get selectedDirectorate =>
      locationState.selectedDirectorate;
  RxBool get isLoadingGovernorates => locationState.isLoadingGovernorates;
  RxBool get isLoadingDirectorates => locationState.isLoadingDirectorates;
  RxnString get governoratesErrorMessage =>
      locationState.governoratesErrorMessage;
  RxnString get directoratesErrorMessage =>
      locationState.directoratesErrorMessage;

  /// خطأ قاتل يمنع عرض النموذج (معرّف غير صالح أو تعذر جلب بيانات الكيان).
  final errorMessage = RxnString();

  int? posId;
  PosEntity? _editingEntity;

  bool get isEditing => posId != null;

  String? get existingLogoUrl =>
      isLogoRemovalRequested.value ? null : _editingEntity?.posProfileLogoUrl;

  void onLogoChanged(File? file) {
    if (file != null) isLogoRemovalRequested.value = false;
  }

  void onLogoRemoved() {
    if (_editingEntity?.posProfileLogoUrl?.isNotEmpty ?? false) {
      isLogoRemovalRequested.value = true;
    }
  }

  @override
  void onInit() {
    super.onInit();
    final rawId = Get.parameters['id'];
    posId = rawId == null ? null : int.tryParse(rawId);
    if (rawId != null && (posId == null || posId! <= 0)) {
      errorMessage.value = 'معرّف نقطة البيع غير صالح.';
      return;
    }
    _initialize();
  }

  Future<void> retryInitialize() async {
    errorMessage.value = null;
    governoratesErrorMessage.value = null;
    directoratesErrorMessage.value = null;
    await _initialize();
  }

  Future<void> _initialize() async {
    final id = posId;
    isLoading.value = id != null;
    await locationState.loadGovernorates();
    if (isClosed || id == null) return;
    try {
      final argument = Get.arguments;
      final entity = argument is PosEntity ? argument : await getPosDetails(id);
      if (isClosed) return;
      _editingEntity = entity;
      nameController.text = entity.posName;
      emailController.text = entity.posEmail ?? '';
      addressController.text = entity.posAddress ?? '';
      await _applyEntityLocation(entity);
    } catch (error) {
      if (!isClosed) errorMessage.value = AppException.sanitizeMessage(error);
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  Future<void> _applyEntityLocation(PosEntity entity) =>
      locationState.setInitialLocation(
        governorateId: entity.governorateId,
        directorateId: entity.directorateId,
        governorateFallback: entity.governorate,
        directorateFallback: entity.directorate,
      );

  Future<void> retryLoadGovernorates() => locationState.retryGovernorates();

  Future<void> retryLoadDirectorates() => locationState.retryDirectorates();

  Future<void> onGovernorateChanged(GovernorateEntity? value) =>
      locationState.onGovernorateChanged(value);

  void onDirectorateChanged(DirectorateEntity? value) =>
      locationState.onDirectorateChanged(value);

  /// يحفظ الكيان ويعيد `true` فقط عند نجاح الحفظ وملاحقة الخروج.
  Future<bool> save() async {
    if (isSaving.value) return false;

    if (!(formKey.currentState?.validate() ?? false)) {
      CustomSnackbar.show(
        type: SnackType.warning,
        title: 'بيانات غير مكتملة',
        message: 'يرجى تصحيح الحقول المطلوبة قبل الحفظ.',
      );
      return false;
    }

    final governorate = selectedGovernorate.value;
    final directorate = selectedDirectorate.value;
    if (!locationState.hasValidSelection ||
        governorate == null ||
        directorate == null) {
      CustomSnackbar.show(
        type: SnackType.warning,
        title: 'الموقع الجغرافي مطلوب',
        message: 'يرجى اختيار المحافظة والمديرية قبل الحفظ.',
      );
      return false;
    }

    try {
      isSaving.value = true;
      await CustomAnimationOverlay.showLoading(
        message: isEditing
            ? 'جاري تحديث بيانات نقطة البيع...'
            : 'جاري إنشاء نقطة البيع...',
      );
      final payload = <String, dynamic>{
        'pos_name': nameController.text.trim(),
        'pos_email': emailController.text.trim().isEmpty
            ? null
            : emailController.text.trim(),
        'governorate_id': governorate.governorateId,
        'directorate_id': directorate.directorateId,
        'pos_address': addressController.text.trim().isEmpty
            ? null
            : addressController.text.trim(),
        if (logo.value != null) '_pos_profile_logo_path': logo.value!.path,
        if (isEditing && isLogoRemovalRequested.value && logo.value == null)
          'pos_profile_logo': null,
      };
      if (isEditing) {
        await updatePos(posId: posId!, payload: payload);
      } else {
        await createPos(payload);
      }
      await CustomAnimationOverlay.showSuccess(
        message: isEditing
            ? 'تم تحديث بيانات نقطة البيع بنجاح.'
            : 'تم إنشاء نقطة البيع بنجاح.',
      );
      Get.back(result: true);
      return true;
    } on AppException catch (error) {
      CustomSnackbar.show(
        type: SnackType.error,
        title: 'تعذر حفظ نقطة البيع',
        message: error.message,
      );
      return false;
    } catch (error) {
      CustomSnackbar.show(
        type: SnackType.error,
        title: 'خطأ غير متوقع',
        message: AppException.sanitizeMessage(error),
      );
      return false;
    } finally {
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
      if (!isClosed) isSaving.value = false;
    }
  }

  @override
  void onClose() {
    locationState.dispose();
    nameController.dispose();
    emailController.dispose();
    addressController.dispose();
    logo.dispose();
    super.onClose();
  }
}
