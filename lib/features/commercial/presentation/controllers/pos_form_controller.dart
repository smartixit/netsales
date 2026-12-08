import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/features/auth/domain/entities/directorate_entity.dart';
import 'package:netsales/features/auth/domain/entities/governorate_entity.dart';
import 'package:netsales/features/auth/domain/usecases/get_directorates_use_case.dart';
import 'package:netsales/features/auth/domain/usecases/get_governorates_use_case.dart';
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
  });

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
  final governorates = <GovernorateEntity>[].obs;
  final directorates = <DirectorateEntity>[].obs;
  final selectedGovernorate = Rxn<GovernorateEntity>();
  final selectedDirectorate = Rxn<DirectorateEntity>();
  final isLoading = false.obs;
  final isLoadingGovernorates = false.obs;
  final isLoadingDirectorates = false.obs;
  final isSaving = false.obs;

  /// خطأ قاتل يمنع عرض النموذج (معرّف غير صالح أو تعذر جلب بيانات الكيان).
  final errorMessage = RxnString();

  /// خطأ تحميل قائمة المحافظات؛ يُعرض داخل قسم الموقع مع إجراء إعادة محاولة
  /// دون إسقاط النموذج بالكامل.
  final governoratesErrorMessage = RxnString();

  /// خطأ تحميل قائمة المديريات؛ يُعرض داخل قسم الموقع مع إجراء إعادة محاولة.
  final directoratesErrorMessage = RxnString();

  int? posId;
  int _directorateRevision = 0;
  PosEntity? _editingEntity;

  bool get isEditing => posId != null;

  String? get existingLogoUrl => _editingEntity?.posProfileLogoUrl;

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
    await _loadGovernorates();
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

  /// تثبيت موقع الكيان في القوائم المنسدلة مع دمج المرجع الناقص.
  ///
  /// قد تفشل قائمة المحافظات أو المديريات الأصلية، أو تكون قائمة مرجعية مقسّمة
  /// لا تحتوي مرجع الكيان. في هذه الحالة نضيف مرجع الكيان نفسه حتى لا يظهر
  /// الحقل فارغاً ويوحي بأن الموقع غير محدد.
  Future<void> _applyEntityLocation(PosEntity entity) async {
    final governorate = _resolveGovernorate(entity);
    selectedGovernorate.value = governorate;
    if (governorate == null) return;

    await _loadDirectorates(governorate.governorateId);
    if (isClosed) return;
    selectedDirectorate.value = _resolveDirectorate(entity);
  }

  GovernorateEntity? _resolveGovernorate(PosEntity entity) {
    final match = governorates.firstWhereOrNull(
      (item) => item.governorateId == entity.governorateId,
    );
    if (match != null) return match;

    final fallback = entity.governorate;
    if (fallback == null) return null;
    if (!governorates.any(
      (item) => item.governorateId == fallback.governorateId,
    )) {
      governorates.add(fallback);
    }
    return fallback;
  }

  DirectorateEntity? _resolveDirectorate(PosEntity entity) {
    final match = directorates.firstWhereOrNull(
      (item) => item.directorateId == entity.directorateId,
    );
    if (match != null) return match;

    final fallback = entity.directorate;
    if (fallback == null) return null;
    if (!directorates.any(
      (item) => item.directorateId == fallback.directorateId,
    )) {
      directorates.add(fallback);
    }
    return fallback;
  }

  Future<void> _loadGovernorates() async {
    isLoadingGovernorates.value = true;
    governoratesErrorMessage.value = null;
    try {
      final result = await getGovernorates.execute();
      if (isClosed) return;
      governorates.assignAll(result);
    } catch (error) {
      if (!isClosed) {
        governoratesErrorMessage.value = AppException.sanitizeMessage(error);
      }
    } finally {
      if (!isClosed) isLoadingGovernorates.value = false;
    }
  }

  /// إعادة محاولة تحميل المحافظات من داخل قسم الموقع.
  Future<void> retryLoadGovernorates() async {
    await _loadGovernorates();
    if (isClosed || governoratesErrorMessage.value != null) return;

    final entity = _editingEntity;
    if (entity == null) return;

    final governorate = _resolveGovernorate(entity);
    selectedGovernorate.value = governorate;
    if (governorate != null && directorates.isEmpty) {
      await _loadDirectorates(governorate.governorateId);
      if (!isClosed) selectedDirectorate.value = _resolveDirectorate(entity);
    }
  }

  /// إعادة محاولة تحميل مديريات المحافظة المحددة.
  Future<void> retryLoadDirectorates() async {
    final governorate = selectedGovernorate.value;
    if (governorate == null) return;

    await _loadDirectorates(governorate.governorateId);
    if (isClosed || directoratesErrorMessage.value != null) return;

    final entity = _editingEntity;
    if (entity != null && selectedDirectorate.value == null) {
      selectedDirectorate.value = _resolveDirectorate(entity);
    }
  }

  Future<void> onGovernorateChanged(GovernorateEntity? value) async {
    selectedGovernorate.value = value;
    selectedDirectorate.value = null;
    directorates.clear();
    directoratesErrorMessage.value = null;
    if (value != null) await _loadDirectorates(value.governorateId);
  }

  Future<void> _loadDirectorates(int governorateId) async {
    final revision = ++_directorateRevision;
    isLoadingDirectorates.value = true;
    directoratesErrorMessage.value = null;
    try {
      final result = await getDirectorates.execute(governorateId);
      if (isClosed || revision != _directorateRevision) return;
      directorates.assignAll(result);
    } catch (error) {
      if (!isClosed && revision == _directorateRevision) {
        directoratesErrorMessage.value = AppException.sanitizeMessage(error);
      }
    } finally {
      if (!isClosed && revision == _directorateRevision) {
        isLoadingDirectorates.value = false;
      }
    }
  }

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
    if (governorate == null || directorate == null) {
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
        if (logo.value != null) '_pos_logo_path': logo.value!.path,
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
    nameController.dispose();
    emailController.dispose();
    addressController.dispose();
    logo.dispose();
    super.onClose();
  }
}
