import 'package:get/get.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/features/auth/domain/entities/directorate_entity.dart';
import 'package:netsales/features/auth/domain/entities/governorate_entity.dart';
import 'package:netsales/features/auth/domain/usecases/get_directorates_use_case.dart';
import 'package:netsales/features/auth/domain/usecases/get_governorates_use_case.dart';

/// Owns the shared administrative-location selection lifecycle for entity forms.
///
/// The same state object is composed by registration and commercial form
/// controllers so loading, empty, error, retry, and dependent-list behavior
/// cannot drift between those flows.
class AdministrativeLocationState {
  AdministrativeLocationState({
    required GetGovernoratesUseCase getGovernorates,
    required GetDirectoratesUseCase getDirectorates,
  }) : _getGovernorates = getGovernorates,
       _getDirectorates = getDirectorates;

  final GetGovernoratesUseCase _getGovernorates;
  final GetDirectoratesUseCase _getDirectorates;

  final governorates = <GovernorateEntity>[].obs;
  final directorates = <DirectorateEntity>[].obs;
  final selectedGovernorate = Rxn<GovernorateEntity>();
  final selectedDirectorate = Rxn<DirectorateEntity>();
  final isLoadingGovernorates = false.obs;
  final isLoadingDirectorates = false.obs;
  final governoratesErrorMessage = RxnString();
  final directoratesErrorMessage = RxnString();

  int _governoratesRequestRevision = 0;
  int _directoratesRequestRevision = 0;
  bool _disposed = false;

  int? _initialGovernorateId;
  int? _initialDirectorateId;
  GovernorateEntity? _initialGovernorateFallback;
  DirectorateEntity? _initialDirectorateFallback;

  bool get hasValidSelection {
    final governorate = selectedGovernorate.value;
    final directorate = selectedDirectorate.value;
    return governorate != null &&
        directorate != null &&
        directorate.governorateId == governorate.governorateId;
  }

  Future<void> loadGovernorates() async {
    final revision = ++_governoratesRequestRevision;
    isLoadingGovernorates.value = true;
    governoratesErrorMessage.value = null;

    try {
      final result = await _getGovernorates.execute();
      if (_disposed || revision != _governoratesRequestRevision) return;
      governorates.assignAll(result);
      _reconcileCurrentGovernorate();
      _restoreInitialGovernorate();
    } catch (error) {
      if (_disposed || revision != _governoratesRequestRevision) return;
      governoratesErrorMessage.value = AppException.sanitizeMessage(error);
      _restoreInitialGovernorate();
    } finally {
      if (!_disposed && revision == _governoratesRequestRevision) {
        isLoadingGovernorates.value = false;
      }
    }
  }

  Future<void> onGovernorateChanged(GovernorateEntity? governorate) async {
    if (_disposed) return;

    _initialGovernorateId = null;
    _initialDirectorateId = null;
    _initialGovernorateFallback = null;
    _initialDirectorateFallback = null;

    selectedGovernorate.value = governorate;
    selectedDirectorate.value = null;
    directorates.clear();
    directoratesErrorMessage.value = null;

    if (governorate == null) {
      ++_directoratesRequestRevision;
      isLoadingDirectorates.value = false;
      return;
    }

    await _loadDirectorates(governorate.governorateId);
  }

  void onDirectorateChanged(DirectorateEntity? directorate) {
    if (_disposed) return;
    final governorate = selectedGovernorate.value;
    if (directorate != null &&
        (governorate == null ||
            directorate.governorateId != governorate.governorateId)) {
      return;
    }
    selectedDirectorate.value = directorate;
  }

  /// Restores the saved location in edit mode, using entity references as a
  /// fallback when the reference endpoints fail or omit the saved record.
  Future<void> setInitialLocation({
    required int? governorateId,
    required int? directorateId,
    GovernorateEntity? governorateFallback,
    DirectorateEntity? directorateFallback,
  }) async {
    if (_disposed) return;

    _initialGovernorateId = governorateId ?? governorateFallback?.governorateId;
    _initialDirectorateId = directorateId ?? directorateFallback?.directorateId;
    _initialGovernorateFallback = governorateFallback;
    _initialDirectorateFallback = directorateFallback;

    directorates.clear();
    selectedDirectorate.value = null;
    _restoreInitialGovernorate();

    final governorate = selectedGovernorate.value;
    if (governorate == null) return;

    await _loadDirectorates(governorate.governorateId);
    if (_disposed) return;
    _restoreInitialDirectorate();
  }

  Future<void> retryGovernorates() async {
    await loadGovernorates();
    if (_disposed || governoratesErrorMessage.value != null) return;

    _restoreInitialGovernorate();
    final governorate = selectedGovernorate.value;
    if (governorate == null) return;

    directorates.clear();
    await _loadDirectorates(governorate.governorateId);
    if (_disposed) return;
    _restoreInitialDirectorate();
  }

  Future<void> retryDirectorates() async {
    final governorate = selectedGovernorate.value;
    if (_disposed || governorate == null) return;

    await _loadDirectorates(governorate.governorateId);
    if (_disposed) return;
    _restoreInitialDirectorate();
  }

  Future<void> _loadDirectorates(int governorateId) async {
    final revision = ++_directoratesRequestRevision;
    isLoadingDirectorates.value = true;
    directoratesErrorMessage.value = null;

    try {
      final result = await _getDirectorates.execute(governorateId);
      if (_disposed || revision != _directoratesRequestRevision) return;
      directorates.assignAll(
        result
            .where((item) => item.governorateId == governorateId)
            .toList(growable: false),
      );
      _reconcileCurrentDirectorate();
      _restoreInitialDirectorate();
    } catch (error) {
      if (_disposed || revision != _directoratesRequestRevision) return;
      directoratesErrorMessage.value = AppException.sanitizeMessage(error);
      _restoreInitialDirectorate();
    } finally {
      if (!_disposed && revision == _directoratesRequestRevision) {
        isLoadingDirectorates.value = false;
      }
    }
  }

  /// Rebinds a user-selected governorate to the latest reference result.
  /// If the selected entry disappeared, invalidate the dependent selection
  /// instead of leaving a stale value that can be submitted to the API.
  void _reconcileCurrentGovernorate() {
    final current = selectedGovernorate.value;
    if (current == null) return;

    final matching = governorates.firstWhereOrNull(
      (item) => item.governorateId == current.governorateId,
    );
    if (matching != null) {
      selectedGovernorate.value = matching;
      return;
    }

    final fallback = _initialGovernorateFallback;
    if (fallback != null && fallback.governorateId == current.governorateId) {
      if (!governorates.any(
        (item) => item.governorateId == fallback.governorateId,
      )) {
        governorates.add(fallback);
      }
      selectedGovernorate.value = fallback;
      return;
    }

    selectedGovernorate.value = null;
    selectedDirectorate.value = null;
    directorates.clear();
    directoratesErrorMessage.value = null;
    ++_directoratesRequestRevision;
    isLoadingDirectorates.value = false;
  }


  /// Rebinds an existing dependent selection to the refreshed list. A manually
  /// selected directorate that no longer exists is cleared; edit-mode entity
  /// references remain a fallback when the API omits the saved record.
  void _reconcileCurrentDirectorate() {
    final current = selectedDirectorate.value;
    final governorate = selectedGovernorate.value;
    if (current == null || governorate == null) return;

    final matching = directorates.firstWhereOrNull(
      (item) =>
          item.directorateId == current.directorateId &&
          item.governorateId == governorate.governorateId,
    );
    if (matching != null) {
      selectedDirectorate.value = matching;
      return;
    }

    final fallback = _initialDirectorateFallback;
    if (fallback != null &&
        fallback.directorateId == current.directorateId &&
        fallback.governorateId == governorate.governorateId) {
      directorates.add(fallback);
      selectedDirectorate.value = fallback;
      return;
    }

    selectedDirectorate.value = null;
  }

  void _restoreInitialGovernorate() {
    final governorateId = _initialGovernorateId;
    if (governorateId == null) return;

    final matching = governorates.firstWhereOrNull(
      (item) => item.governorateId == governorateId,
    );
    final governorate =
        matching ??
        (_initialGovernorateFallback?.governorateId == governorateId
            ? _initialGovernorateFallback
            : null);
    if (governorate == null) return;

    if (!governorates.any(
      (item) => item.governorateId == governorate.governorateId,
    )) {
      governorates.add(governorate);
    }
    selectedGovernorate.value = governorate;
  }

  void _restoreInitialDirectorate() {
    final governorate = selectedGovernorate.value;
    final directorateId = _initialDirectorateId;
    if (governorate == null || directorateId == null) return;

    final matching = directorates.firstWhereOrNull(
      (item) =>
          item.directorateId == directorateId &&
          item.governorateId == governorate.governorateId,
    );
    final fallback = _initialDirectorateFallback;
    final directorate =
        matching ??
        (fallback?.directorateId == directorateId &&
                fallback?.governorateId == governorate.governorateId
            ? fallback
            : null);
    if (directorate == null) return;

    if (!directorates.any(
      (item) => item.directorateId == directorate.directorateId,
    )) {
      directorates.add(directorate);
    }
    selectedDirectorate.value = directorate;
  }

  void dispose() {
    _disposed = true;
    ++_governoratesRequestRevision;
    ++_directoratesRequestRevision;
  }
}
