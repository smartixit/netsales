import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/features/auth/domain/entities/directorate_entity.dart';
import 'package:netsales/features/auth/domain/entities/governorate_entity.dart';
import 'package:netsales/features/auth/domain/usecases/get_directorates_use_case.dart';
import 'package:netsales/features/auth/domain/usecases/get_governorates_use_case.dart';
import 'package:netsales/features/auth/presentation/controllers/administrative_location_state.dart';
import 'package:netsales/features/commercial/domain/usecases/create_network_use_case.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/usecases/get_network_details_use_case.dart';
import 'package:netsales/features/commercial/domain/usecases/update_network_use_case.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

class NetworkFormController extends GetxController {
  NetworkFormController({
    required this.getGovernorates,
    required this.getDirectorates,
    required this.createNetwork,
    required this.updateNetwork,
    required this.getNetworkDetails,
  }) : locationState = AdministrativeLocationState(
         getGovernorates: getGovernorates,
         getDirectorates: getDirectorates,
       );

  final GetGovernoratesUseCase getGovernorates;
  final GetDirectoratesUseCase getDirectorates;
  final CreateNetworkUseCase createNetwork;
  final UpdateNetworkUseCase updateNetwork;
  final GetNetworkDetailsUseCase getNetworkDetails;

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

  int? networkId;
  NetworkEntity? _editingEntity;

  bool get isEditing => networkId != null;

  String? get existingLogoUrl => isLogoRemovalRequested.value
      ? null
      : _editingEntity?.networkProfileLogoUrl;

  void onLogoChanged(File? file) {
    if (file != null) isLogoRemovalRequested.value = false;
  }

  void onLogoRemoved() {
    if (_editingEntity?.networkProfileLogoUrl?.isNotEmpty ?? false) {
      isLogoRemovalRequested.value = true;
    }
  }

  @override
  void onInit() {
    super.onInit();
    final rawId = Get.parameters['id'];
    networkId = rawId == null ? null : int.tryParse(rawId);
    if (rawId != null && (networkId == null || networkId! <= 0)) {
      errorMessage.value = 'معرّف الشبكة غير صالح.';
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
    final id = networkId;
    isLoading.value = id != null;
    await locationState.loadGovernorates();
    if (isClosed || id == null) return;
    try {
      final argument = Get.arguments;
      final entity = argument is NetworkEntity
          ? argument
          : await getNetworkDetails(id);
      if (isClosed) return;
      _editingEntity = entity;
      nameController.text = entity.networkName;
      emailController.text = entity.networkEmail ?? '';
      addressController.text = entity.networkAddress ?? '';
      await _applyEntityLocation(entity);
    } catch (error) {
      if (!isClosed) errorMessage.value = AppException.sanitizeMessage(error);
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  Future<void> _applyEntityLocation(NetworkEntity entity) =>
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
            ? 'جاري تحديث بيانات الشبكة...'
            : 'جاري إنشاء الشبكة...',
      );
      final payload = <String, dynamic>{
        'network_name': nameController.text.trim(),
        'network_email': emailController.text.trim().isEmpty
            ? null
            : emailController.text.trim(),
        'governorate_id': governorate.governorateId,
        'directorate_id': directorate.directorateId,
        'network_address': addressController.text.trim().isEmpty
            ? null
            : addressController.text.trim(),
        if (logo.value != null) '_network_profile_logo_path': logo.value!.path,
        if (isEditing && isLogoRemovalRequested.value && logo.value == null)
          'network_profile_logo': null,
      };
      if (isEditing) {
        await updateNetwork(networkId: networkId!, payload: payload);
      } else {
        await createNetwork(payload);
      }
      await CustomAnimationOverlay.showSuccess(
        message: isEditing
            ? 'تم تحديث بيانات الشبكة بنجاح.'
            : 'تم إنشاء الشبكة بنجاح.',
      );
      Get.back(result: true);
      return true;
    } on AppException catch (error) {
      CustomSnackbar.show(
        type: SnackType.error,
        title: 'تعذر حفظ الشبكة',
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
