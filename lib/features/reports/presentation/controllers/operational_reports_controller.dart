import 'package:netsales/features/reports/domain/entities/operational_report_filter_display.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:document_engine/document_engine.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/api_constants.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/core/services/file_export_service.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/features/commercial/domain/usecases/get_network_pos_list_use_case.dart';
import 'package:netsales/features/reports/data/services/operational_report_document_service.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_export.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_catalog.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_record.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_summary.dart';
import 'package:netsales/features/reports/domain/usecases/operational_report_use_cases.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

class OperationalReportsController extends GetxController {
  OperationalReportsController({
    required this.getReportCatalogUseCase,
    required this.getReportUseCase,
    required this.getSummaryUseCase,
    required this.requestExportUseCase,
    required this.getExportStatusUseCase,
    required this.downloadExportUseCase,
    required this.getNetworkPosListUseCase,
    required this.saveSummaryPdfUseCase,
    required this.saveDetailedPdfUseCase,
    required this.shareSummaryPdfUseCase,
    required this.printSummaryPdfUseCase,
    required this.getPresetsUseCase,
    required this.savePresetUseCase,
    required this.updatePresetUseCase,
    required this.deletePresetUseCase,
  });

  final GetOperationalReportCatalogUseCase getReportCatalogUseCase;
  final GetOperationalReportUseCase getReportUseCase;
  final Rxn<OperationalReportCatalog> catalog = Rxn<OperationalReportCatalog>();
  final Rx<ReportCriteria> criteria = ReportCriteria().obs;
  final Rx<ReportPresentationOptions> presentation =
      ReportPresentationOptions().obs;
  final GetOperationalReportSummaryUseCase getSummaryUseCase;
  final RequestOperationalReportExportUseCase requestExportUseCase;
  final GetOperationalReportExportStatusUseCase getExportStatusUseCase;
  final DownloadOperationalReportExportUseCase downloadExportUseCase;
  final GetNetworkPosListUseCase getNetworkPosListUseCase;
  final SaveOperationalReportSummaryPdfUseCase saveSummaryPdfUseCase;
  final SaveOperationalReportDetailedPdfUseCase saveDetailedPdfUseCase;
  final ShareOperationalReportSummaryPdfUseCase shareSummaryPdfUseCase;
  final PrintOperationalReportSummaryPdfUseCase printSummaryPdfUseCase;
  final GetOperationalReportPresetsUseCase getPresetsUseCase;
  final SaveOperationalReportPresetUseCase savePresetUseCase;
  final UpdateOperationalReportPresetUseCase updatePresetUseCase;
  final DeleteOperationalReportPresetUseCase deletePresetUseCase;

  final reports = <OperationalReportRecord>[].obs;
  final savedPresets = <SavedReportPreset>[].obs;
  final isLoadingPresets = false.obs;
  final isSavingPreset = false.obs;
  final isDeletingPreset = false.obs;
  int _presetRevision = 0;
  final Rxn<OperationalReportSummary> summary = Rxn<OperationalReportSummary>();
  final activeReportPane = 0.obs;
  final RxnString summaryError = RxnString();
  final selectedType = Rxn<OperationalReportType>();
  final selectedPosId = RxnInt();
  final posOptions = <NetworkPosLinkEntity>[].obs;
  final nextCursor = RxnString();
  final posCursor = RxnString();

  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final isLoadingPos = false.obs;
  final isLoadingMorePos = false.obs;
  final isExportActionRunning = false.obs;
  final isCheckingExport = false.obs;
  final isPdfActionRunning = false.obs;
  final errorMessage = RxnString();
  final loadMoreError = RxnString();
  final posError = RxnString();
  final exportJob = Rxn<OperationalReportExport>();

  Timer? _criteriaDebounce;
  final Map<String, TextEditingController> _criteriaTextControllers = {};
  final Map<String, RxnString> _choiceValues = {};
  int _requestRevision = 0;
  int _scopeRevision = 0;
  int _exportActionRevision = 0;
  int _documentActionRevision = 0;
  int _loadingOverlayOperations = 0;
  bool _ownsLoadingOverlay = false;
  int _posRevision = 0;
  final Set<String> _seenReportCursors = <String>{};
  String _posSearchQuery = '';
  int? _networkId;
  int? _workspacePosId;
  bool _isNetworkWorkspace = true;
  bool _scopeConfigured = false;
  String? _organizationName;
  String? _logoUrl;

  bool get hasMore => nextCursor.value?.trim().isNotEmpty ?? false;
  bool get hasMorePos => posCursor.value?.trim().isNotEmpty ?? false;
  bool get hasNetworkScope => _networkId != null;
  bool get hasPosScope => _workspacePosId != null;

  String get reportOrganizationName {
    final value = _organizationName?.trim();
    return value == null || value.isEmpty ? 'NetSales' : value;
  }

  String? get reportLogoUrl => _logoUrl;

  String get reportCurrencyCode =>
      summary.value?.values['currency_code']?.toString() ?? '';

  String get reportScopeLabel {
    if (!_isNetworkWorkspace) return 'نقطة البيع الحالية';
    if (selectedReportEntry?.access.posSelection == 'forbidden') {
      return 'نطاق الشبكة بالكامل';
    }
    final posId = selectedPosId.value;
    if (posId == null) return 'جميع نقاط البيع';
    final link = posOptions.firstWhereOrNull((item) => item.posId == posId);
    return link?.pos?.posName ?? 'نقطة بيع #$posId';
  }

  List<OperationalReportType> get availableTypes =>
      catalog.value?.availableTypes ?? const <OperationalReportType>[];

  OperationalReportCatalogEntry? get selectedReportEntry {
    final type = selectedType.value;
    return type == null ? null : catalog.value?.entryFor(type);
  }

  String? get selectedPageProfileId {
    final pageProfileIds = selectedReportEntry?.definition.pageProfileIds;
    if (pageProfileIds == null || pageProfileIds.isEmpty) return null;
    final selected = presentation.value.pageProfileId;
    return selected != null && pageProfileIds.contains(selected)
        ? selected
        : pageProfileIds.first;
  }

  String reportLabel(OperationalReportType type) =>
      catalog.value?.entryFor(type)?.label ?? type.wireValue;

  List<OperationalReportFilterDisplay> get activeFilterDisplays {
    final entry = selectedReportEntry;
    if (entry == null) return const [];
    return entry.definition.filters
        .where((filter) => criteria.value.filters.containsKey(filter.id))
        .map((filter) {
          final value = criteria.value.filters[filter.id]!;
          final displayValue = switch (value) {
            ReportTextFilterValue() => value.value,
            ReportIntegerFilterValue() => value.value.toString(),
            ReportDecimalFilterValue() => value.value,
            ReportDateFilterValue() => _dateText(value.value),
            ReportDateRangeFilterValue() =>
              '${value.start == null ? '—' : _dateText(value.start!)} — ${value.end == null ? '—' : _dateText(value.end!)}',
            ReportBooleanFilterValue() => value.value ? 'نعم' : 'لا',
            ReportChoiceFilterValue() =>
              entry.choiceLabels[filter.id]?[value.value] ?? value.value,
            ReportChoicesFilterValue() =>
              value.values
                  .map(
                    (choice) =>
                        entry.choiceLabels[filter.id]?[choice] ?? choice,
                  )
                  .join('، '),
          };
          return OperationalReportFilterDisplay(
            id: filter.id,
            label: entry.filterLabels[filter.labelKey] ?? filter.id,
            value: displayValue,
          );
        })
        .toList(growable: false);
  }

  TextEditingController textControllerFor(ReportFilterDefinition filter) {
    return _criteriaTextControllers.putIfAbsent(filter.id, () {
      final value = criteria.value.filters[filter.id];
      final initial = switch (value) {
        ReportTextFilterValue() => value.value,
        ReportIntegerFilterValue() => value.value.toString(),
        ReportDecimalFilterValue() => value.value,
        ReportDateFilterValue() => _dateText(value.value),
        _ => '',
      };
      return TextEditingController(text: initial);
    });
  }

  RxnString choiceValueFor(String filterId) {
    return _choiceValues.putIfAbsent(filterId, () {
      final value = criteria.value.filters[filterId];
      return RxnString(value is ReportChoiceFilterValue ? value.value : null);
    });
  }

  void setFilterValue(String filterId, ReportFilterValue? value) {
    final filters = Map<String, ReportFilterValue>.of(criteria.value.filters);
    if (value == null) {
      filters.remove(filterId);
    } else {
      filters[filterId] = value;
    }
    updateCriteria(ReportCriteria(filters: filters));
  }

  void updateCriteria(ReportCriteria value) {
    final definition = selectedReportEntry?.definition;
    if (definition == null) return;

    final issues = value.validateAgainst(definition);
    criteria.value = value;
    _invalidateExportActions();
    for (final entry in _choiceValues.entries) {
      final selected = value.filters[entry.key];
      entry.value.value = selected is ReportChoiceFilterValue
          ? selected.value
          : null;
    }
    summary.value = null;
    summaryError.value = null;
    reports.clear();
    nextCursor.value = null;
    ++_requestRevision;
    isLoading.value = false;
    isLoadingMore.value = false;

    _criteriaDebounce?.cancel();
    if (issues.isNotEmpty) return;

    _criteriaDebounce = Timer(const Duration(milliseconds: 350), () {
      loadReport(refresh: true);
    });
  }

  void updatePresentation(ReportPresentationOptions value) {
    final definition = selectedReportEntry?.definition;
    if (definition == null || value.validateAgainst(definition).isNotEmpty) {
      return;
    }
    presentation.value = value;
    ++_documentActionRevision;
    isPdfActionRunning.value = false;
  }

  ReportCriteria _effectiveCriteria() => criteria.value;

  String _dateText(DateTime value) {
    final local = value.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }

  void selectReportPane(int index) {
    if (index == 0) {
      activeReportPane.value = 0;
      return;
    }
    if (index == 1) {
      unawaited(showReportSummary());
      return;
    }
    if (index == 2) {
      unawaited(_showReportRecords());
    }
  }

  Future<void> showReportSummary() async {
    final definition = selectedReportEntry?.definition;
    if (definition == null) return;

    if (criteria.value.validateAgainst(definition).isNotEmpty) {
      activeReportPane.value = 0;
      CustomSnackbar.show(
        title: 'معايير التقرير غير مكتملة',
        message: 'أكمل الحقول المطلوبة وصحح القيم قبل عرض النتائج.',
        type: SnackType.warning,
      );
      return;
    }

    activeReportPane.value = 1;
    if (summary.value == null && !isLoading.value) {
      await loadReport(refresh: true);
    }
  }

  Future<void> _showReportRecords() async {
    final definition = selectedReportEntry?.definition;
    if (definition == null) return;

    if (criteria.value.validateAgainst(definition).isNotEmpty) {
      activeReportPane.value = 0;
      CustomSnackbar.show(
        title: 'معايير التقرير غير مكتملة',
        message: 'أكمل الحقول المطلوبة وصحح القيم قبل عرض السجلات.',
        type: SnackType.warning,
      );
      return;
    }

    activeReportPane.value = 2;
    if (summary.value == null && !isLoading.value) {
      await loadReport(refresh: true);
    }
  }

  Future<bool> _loadReportCatalog({required int scopeRevision}) async {
    final networkId = _networkId;
    if (networkId == null) {
      if (scopeRevision == _scopeRevision) catalog.value = null;
      return false;
    }

    try {
      final result = await getReportCatalogUseCase(
        networkId: networkId,
        posId: _isNetworkWorkspace ? null : _workspacePosId,
      );
      if (scopeRevision != _scopeRevision || networkId != _networkId) {
        return false;
      }
      catalog.value = result;
      return true;
    } catch (_) {
      if (scopeRevision == _scopeRevision && networkId == _networkId) {
        catalog.value = null;
      }
      rethrow;
    }
  }

  void _invalidateExportActions() {
    ++_exportActionRevision;
    ++_documentActionRevision;
    exportJob.value = null;
    isExportActionRunning.value = false;
    isCheckingExport.value = false;
    isPdfActionRunning.value = false;
  }

  bool get canExport {
    final type = selectedType.value;
    final exportPermission = selectedReportEntry?.access.exportPermission;
    return type != null &&
        selectedReportEntry?.access.available == true &&
        exportPermission != null &&
        PermissionService.to.can(exportPermission);
  }

  bool get requiresPosSelection =>
      selectedReportEntry?.access.posSelection == 'required' &&
      _isNetworkWorkspace &&
      selectedPosId.value == null;

  int? get _queryPosId {
    if (selectedReportEntry?.access.posSelection == 'forbidden') {
      return null;
    }
    return _isNetworkWorkspace ? selectedPosId.value : _workspacePosId;
  }

  bool needsScope({
    required int? networkId,
    required int? posId,
    required bool isNetworkWorkspace,
    String? organizationName,
    String? logoUrl,
  }) =>
      !_scopeConfigured ||
      _networkId != networkId ||
      _workspacePosId != posId ||
      _isNetworkWorkspace != isNetworkWorkspace ||
      _organizationName != organizationName ||
      _logoUrl != logoUrl;

  Future<void> configureScope({
    required int? networkId,
    required int? posId,
    required bool isNetworkWorkspace,
    String? organizationName,
    String? logoUrl,
    OperationalReportType? preferredType,
  }) async {
    if (!needsScope(
      networkId: networkId,
      posId: posId,
      isNetworkWorkspace: isNetworkWorkspace,
      organizationName: organizationName,
      logoUrl: logoUrl,
    )) {
      if (preferredType != null &&
          selectedType.value != preferredType &&
          availableTypes.contains(preferredType)) {
        await selectType(preferredType);
      }
      return;
    }

    final scopeRevision = ++_scopeRevision;
    ++_presetRevision;
    _scopeConfigured = true;
    activeReportPane.value = 0;
    _networkId = networkId;
    _workspacePosId = posId;
    _isNetworkWorkspace = isNetworkWorkspace;
    _organizationName = organizationName;
    _logoUrl = logoUrl;
    _criteriaDebounce?.cancel();
    _criteriaDebounce = null;
    ++_requestRevision;
    ++_posRevision;
    _invalidateExportActions();
    savedPresets.clear();
    isLoadingPresets.value = false;
    isSavingPreset.value = false;
    isDeletingPreset.value = false;
    isLoadingPos.value = false;
    isLoadingMorePos.value = false;
    reports.clear();
    summary.value = null;
    summaryError.value = null;
    nextCursor.value = null;
    errorMessage.value = null;
    loadMoreError.value = null;
    criteria.value = ReportCriteria();
    for (final selection in _choiceValues.values) {
      selection.value = null;
    }
    presentation.value = ReportPresentationOptions();
    for (final controller in _criteriaTextControllers.values) {
      controller.clear();
    }
    _seenReportCursors.clear();

    _posSearchQuery = '';
    if (!isNetworkWorkspace) {
      selectedPosId.value = posId;
      posOptions.clear();
      posCursor.value = null;
      posError.value = null;
    } else {
      selectedPosId.value = null;
      if (networkId != null) {
        unawaited(loadPosOptions(refresh: true));
      } else {
        posOptions.clear();
      }
    }

    try {
      final loaded = await _loadReportCatalog(scopeRevision: scopeRevision);
      if (!loaded || scopeRevision != _scopeRevision) return;
    } catch (error) {
      if (scopeRevision != _scopeRevision) return;
      errorMessage.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل كتالوج التقارير. يرجى المحاولة مجدداً.',
      );
      isLoading.value = false;
      return;
    }

    if (scopeRevision != _scopeRevision) return;
    final types = availableTypes;
    if (types.isEmpty) {
      selectedType.value = null;
      isLoading.value = false;
      return;
    }
    final initialType = preferredType != null && types.contains(preferredType)
        ? preferredType
        : types.contains(selectedType.value)
        ? selectedType.value
        : types.first;
    selectedType.value = initialType;
    await loadReport(refresh: true);
    if (scopeRevision != _scopeRevision) return;
    await loadSavedPresets();
  }

  @override
  void onClose() {
    ++_scopeRevision;
    ++_presetRevision;
    ++_exportActionRevision;
    ++_documentActionRevision;
    _criteriaDebounce?.cancel();
    for (final controller in _criteriaTextControllers.values) {
      controller.dispose();
    }
    _criteriaTextControllers.clear();
    _choiceValues.clear();
    ++_requestRevision;
    ++_posRevision;
    ++_presetRevision;
    super.onClose();
  }

  Future<void> selectType(OperationalReportType type) async {
    if (!availableTypes.contains(type) || selectedType.value == type) return;
    activeReportPane.value = 0;
    selectedType.value = type;
    _invalidateExportActions();
    _criteriaDebounce?.cancel();
    criteria.value = ReportCriteria();
    for (final selection in _choiceValues.values) {
      selection.value = null;
    }
    presentation.value = ReportPresentationOptions();
    for (final controller in _criteriaTextControllers.values) {
      controller.clear();
    }
    exportJob.value = null;
    await loadReport(refresh: true);
    await loadSavedPresets();
  }

  Future<void> selectPos(int? posId) async {
    if (selectedPosId.value == posId) return;
    selectedPosId.value = posId;
    _invalidateExportActions();
    await loadReport(refresh: true);
    await loadSavedPresets();
  }

  Future<void> loadSavedPresets() async {
    final type = selectedType.value;
    final networkId = _networkId;
    final posId = _queryPosId;
    final scopeRevision = _scopeRevision;
    if (type == null || networkId == null) {
      savedPresets.clear();
      return;
    }

    final revision = ++_presetRevision;
    isLoadingPresets.value = true;
    bool isCurrentRequest() =>
        revision == _presetRevision &&
        scopeRevision == _scopeRevision &&
        networkId == _networkId &&
        type == selectedType.value &&
        posId == _queryPosId;

    try {
      final result = await getPresetsUseCase(
        type: type,
        networkId: networkId,
        posId: posId,
      );
      if (isCurrentRequest()) savedPresets.assignAll(result);
    } catch (error) {
      if (isCurrentRequest()) {
        savedPresets.clear();
        CustomSnackbar.show(
          title: 'تعذر تحميل الإعدادات المحفوظة',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تعذر تحميل إعدادات التقرير.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (isCurrentRequest()) isLoadingPresets.value = false;
    }
  }

  Future<void> _beginActionLoading(String message) async {
    _loadingOverlayOperations++;
    if (_loadingOverlayOperations == 1 && !CustomAnimationOverlay.isShowing) {
      _ownsLoadingOverlay = true;
      await CustomAnimationOverlay.showLoading(message: message);
    }
  }

  Future<void> _endActionLoading() async {
    if (_loadingOverlayOperations == 0) return;
    _loadingOverlayOperations--;
    if (_loadingOverlayOperations == 0 && _ownsLoadingOverlay) {
      _ownsLoadingOverlay = false;
      await CustomAnimationOverlay.hide();
    }
  }

  Future<void> savePreset(String name) async {
    final type = selectedType.value;
    final networkId = _networkId;
    final posId = _queryPosId;
    final scopeRevision = _scopeRevision;
    final definition = selectedReportEntry?.definition;
    final normalizedName = name.trim();
    if (type == null ||
        networkId == null ||
        definition == null ||
        normalizedName.isEmpty ||
        isSavingPreset.value) {
      return;
    }

    final criteriaSnapshot = criteria.value;
    final presentationSnapshot = presentation.value;
    bool isCurrentScope() =>
        scopeRevision == _scopeRevision &&
        networkId == _networkId &&
        type == selectedType.value &&
        posId == _queryPosId;

    var succeeded = false;
    var successMessage = 'تم حفظ تكوين التقرير ضمن نطاق العمل الحالي.';
    isSavingPreset.value = true;
    try {
      await _beginActionLoading('جارٍ حفظ إعداد التقرير...');
      final existing = savedPresets.firstWhereOrNull(
        (item) => item.name.toLowerCase() == normalizedName.toLowerCase(),
      );
      final saved = existing == null
          ? await savePresetUseCase(
              type: type,
              networkId: networkId,
              posId: posId,
              name: normalizedName,
              reportSchemaVersion: definition.schemaVersion,
              criteria: criteriaSnapshot,
              presentation: presentationSnapshot,
            )
          : await updatePresetUseCase(
              presetId: existing.id,
              type: type,
              networkId: networkId,
              posId: posId,
              name: normalizedName,
              reportSchemaVersion: definition.schemaVersion,
              criteria: criteriaSnapshot,
              presentation: presentationSnapshot,
            );
      if (!isCurrentScope()) return;

      savedPresets.removeWhere((item) => item.id == saved.id);
      savedPresets.insert(0, saved);
      succeeded = true;
      successMessage = existing == null
          ? 'تم حفظ إعداد التقرير بنجاح.'
          : 'تم تحديث إعداد التقرير بنجاح.';
    } on AppException catch (error) {
      if (isCurrentScope()) {
        CustomSnackbar.show(
          title: 'تعذر حفظ الإعداد',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (isCurrentScope()) {
        CustomSnackbar.show(
          title: 'تعذر حفظ الإعداد',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'رفض الخادم حفظ إعداد التقرير.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (scopeRevision == _scopeRevision) {
        isSavingPreset.value = false;
      }
      await _endActionLoading();
    }

    if (succeeded && isCurrentScope()) {
      try {
        await CustomAnimationOverlay.showSuccess(message: successMessage);
      } catch (_) {
        // The preset was persisted; visual feedback must not reverse that result.
      }
    }
  }

  void applyPreset(SavedReportPreset preset) {
    activeReportPane.value = 0;
    final definition = selectedReportEntry?.definition;
    if (definition == null) return;
    if (preset.assessAgainst(definition).requiresReview) {
      CustomSnackbar.show(
        title: 'الإعداد يحتاج إلى مراجعة',
        message: 'تغير مخطط التقرير أو بعض خياراته؛ لم نطبق الإعداد القديم تلقائياً.',
        type: SnackType.warning,
      );
      return;
    }
    updateCriteria(preset.criteria);
    updatePresentation(preset.presentation);
  }

  Future<void> deletePreset(SavedReportPreset preset) async {
    final type = selectedType.value;
    final networkId = _networkId;
    final posId = _queryPosId;
    final scopeRevision = _scopeRevision;
    if (type == null || networkId == null || isDeletingPreset.value) {
      return;
    }

    bool isCurrentScope() =>
        scopeRevision == _scopeRevision &&
        networkId == _networkId &&
        type == selectedType.value &&
        posId == _queryPosId;

    var succeeded = false;
    isDeletingPreset.value = true;
    try {
      await _beginActionLoading('جارٍ حذف الإعداد المحفوظ...');
      await deletePresetUseCase(
        presetId: preset.id,
        type: type,
        networkId: networkId,
        posId: posId,
      );
      if (isCurrentScope()) {
        savedPresets.removeWhere((item) => item.id == preset.id);
        succeeded = true;
      }
    } on AppException catch (error) {
      if (isCurrentScope()) {
        CustomSnackbar.show(
          title: 'تعذر حذف الإعداد',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (isCurrentScope()) {
        CustomSnackbar.show(
          title: 'تعذر حذف الإعداد',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تعذر حذف الإعداد المحفوظ.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (scopeRevision == _scopeRevision) {
        isDeletingPreset.value = false;
      }
      await _endActionLoading();
    }

    if (succeeded && isCurrentScope()) {
      try {
        await CustomAnimationOverlay.showSuccess(
          message: 'تم حذف إعداد التقرير بنجاح.',
        );
      } catch (_) {
        // The delete request already succeeded.
      }
    }
  }

  Future<void> clearFilters() async {
    await _beginActionLoading('جارٍ تحديث التقرير بعد مسح عوامل التصفية...');
    try {
      _invalidateExportActions();
      _criteriaDebounce?.cancel();
      criteria.value = ReportCriteria();
      for (final controller in _criteriaTextControllers.values) {
        controller.clear();
      }
      for (final selection in _choiceValues.values) {
        selection.value = null;
      }
      if (_isNetworkWorkspace) {
        selectedPosId.value = null;
        _posSearchQuery = '';
        unawaited(loadPosOptions(refresh: true, search: ''));
      }
      await loadReport(refresh: true);
      await loadSavedPresets();
    } finally {
      await _endActionLoading();
    }
  }

  Future<void> searchPosOptions(String query) async {
    final normalized = query.trim();
    if (normalized == _posSearchQuery && posOptions.isNotEmpty) return;
    await loadPosOptions(refresh: true, search: normalized);
  }

  Future<void> loadPosOptions({bool refresh = false, String? search}) async {
    final networkId = _networkId;
    if (!_isNetworkWorkspace || networkId == null) return;
    if (!refresh &&
        (isLoadingPos.value || isLoadingMorePos.value || !hasMorePos)) {
      return;
    }

    if (refresh) {
      _posSearchQuery = search?.trim() ?? '';
    }
    final revision = ++_posRevision;
    if (refresh) {
      isLoadingPos.value = true;
      isLoadingMorePos.value = false;
      posError.value = null;
      posOptions.clear();
      posCursor.value = null;
    } else {
      isLoadingMorePos.value = true;
      posError.value = null;
    }

    try {
      final result = await getNetworkPosListUseCase(
        networkId: networkId,
        cursor: refresh ? null : posCursor.value,
        status: true,
        search: _posSearchQuery.isEmpty ? null : _posSearchQuery,
        perPage: 50,
      );
      if (revision != _posRevision || networkId != _networkId) return;
      final known = posOptions.map((item) => item.posId).toSet();
      posOptions.addAll(
        result.items.where((item) => item.posId > 0 && known.add(item.posId)),
      );
      posCursor.value = result.nextCursor;
      if (selectedPosId.value != null &&
          !posOptions.any((item) => item.posId == selectedPosId.value)) {
        selectedPosId.value = null;
      }
    } catch (error) {
      if (revision == _posRevision) {
        posError.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل نقاط البيع المرتبطة بالشبكة.',
        );
      }
    } finally {
      if (revision == _posRevision) {
        isLoadingPos.value = false;
        isLoadingMorePos.value = false;
      }
    }
  }

  String _reportRecordIdentity(
    OperationalReportRecord record,
    OperationalReportType type,
  ) {
    final identity = switch (type) {
      OperationalReportType.sales ||
      OperationalReportType.debtAging => record.textAt(
        'invoice_id',
        fallback: record.textAt('invoice_uuid', fallback: ''),
      ),
      OperationalReportType.expenses => record.textAt(
        'expense_id',
        fallback: record.textAt('expense_uuid', fallback: ''),
      ),
      OperationalReportType.networkWallet ||
      OperationalReportType.posWallet => record.textAt('log_id', fallback: ''),
      OperationalReportType.requests => record.textAt(
        'request_id',
        fallback: record.textAt('request_uuid', fallback: ''),
      ),
      _ => record.textAt(
        'id',
        fallback: record.textAt(
          'uuid',
          fallback: record.textAt('reference', fallback: ''),
        ),
      ),
    };

    return identity.isEmpty ? record.values.toString() : identity;
  }

  Future<void> loadReport({bool refresh = false}) async {
    if (refresh) {
      _criteriaDebounce?.cancel();
      _criteriaDebounce = null;
      summary.value = null;
      summaryError.value = null;
    }
    final networkId = _networkId;
    final type = selectedType.value;
    if (networkId == null || type == null) {
      reports.clear();
      nextCursor.value = null;
      isLoading.value = false;
      isLoadingMore.value = false;
      return;
    }
    if (!_isNetworkWorkspace && _workspacePosId == null) {
      reports.clear();
      nextCursor.value = null;
      isLoading.value = false;
      isLoadingMore.value = false;
      errorMessage.value = 'حدد نقطة البيع النشطة أولاً لعرض تقاريرها.';
      return;
    }
    if (requiresPosSelection) {
      reports.clear();
      nextCursor.value = null;
      isLoading.value = false;
      isLoadingMore.value = false;
      errorMessage.value = 'حدد نقطة بيع لعرض كشف حساب محفظتها.';
      return;
    }
    final viewPermission = selectedReportEntry?.access.viewPermission;
    if (selectedReportEntry?.access.available != true ||
        viewPermission == null ||
        !PermissionService.to.can(viewPermission)) {
      reports.clear();
      nextCursor.value = null;
      isLoading.value = false;
      isLoadingMore.value = false;
      errorMessage.value = 'لا تملك صلاحية عرض هذا التقرير.';
      return;
    }
    if (!refresh && (isLoading.value || isLoadingMore.value || !hasMore)) {
      return;
    }

    final revision = ++_requestRevision;
    final requestedPosId = _queryPosId;
    final requestedCursor = refresh ? null : nextCursor.value;
    if (refresh) {
      isLoading.value = true;
      isLoadingMore.value = false;
      errorMessage.value = null;
      loadMoreError.value = null;
      _seenReportCursors.clear();
      nextCursor.value = null;
    } else {
      if (requestedCursor == null || !_seenReportCursors.add(requestedCursor)) {
        loadMoreError.value = 'توقف تحميل التقرير بسبب تكرار مؤشر الصفحة.';
        return;
      }
      isLoadingMore.value = true;
      loadMoreError.value = null;
    }

    try {
      final PaginatedList<OperationalReportRecord> page =
          await getReportUseCase(
            type: type,
            networkId: networkId,
            posId: requestedPosId,
            criteria: _effectiveCriteria(),
            cursor: requestedCursor,
          );
      if (revision != _requestRevision ||
          networkId != _networkId ||
          type != selectedType.value ||
          requestedPosId != _queryPosId) {
        return;
      }

      if (page.nextCursor != null &&
          (page.nextCursor == requestedCursor ||
              _seenReportCursors.contains(page.nextCursor))) {
        throw const AppException(
          'توقف تحميل التقرير لأن الخادم أعاد مؤشر صفحة سبق استخدامه.',
        );
      }

      final seenRecords = reports
          .map((record) => _reportRecordIdentity(record, type))
          .toSet();
      final uniquePageItems = page.items.where(
        (record) => seenRecords.add(_reportRecordIdentity(record, type)),
      );

      if (refresh) {
        reports.assignAll(uniquePageItems);
      } else {
        reports.addAll(uniquePageItems);
      }
      nextCursor.value = page.nextCursor;
      errorMessage.value = null;

      if (refresh) {
        try {
          final reportSummary = await getSummaryUseCase(
            type: type,
            networkId: networkId,
            posId: requestedPosId,
            criteria: _effectiveCriteria(),
          );
          if (revision == _requestRevision) {
            summary.value = reportSummary;
            summaryError.value = null;
          }
        } catch (summaryFailure) {
          if (revision == _requestRevision) {
            summary.value = null;
            summaryError.value = AppException.sanitizeMessage(
              summaryFailure,
              fallback: 'تعذر تحميل إجماليات التقرير.',
            );
          }
        }
      }
    } catch (error) {
      if (revision != _requestRevision) return;
      if (!refresh && requestedCursor != null) {
        _seenReportCursors.remove(requestedCursor);
      }
      final message = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل سجلات التقرير.',
      );
      if (refresh) {
        errorMessage.value = message;
      } else {
        loadMoreError.value = message;
      }
    } finally {
      if (revision == _requestRevision) {
        isLoading.value = false;
        isLoadingMore.value = false;
      }
    }
  }

  Future<void> requestExport() async {
    final type = selectedType.value;
    final networkId = _networkId;
    final posId = _queryPosId;
    final scopeRevision = _scopeRevision;
    if (type == null ||
        networkId == null ||
        isExportActionRunning.value ||
        !canExport) {
      return;
    }
    if (requiresPosSelection) {
      CustomSnackbar.show(
        title: 'نقطة البيع مطلوبة',
        message: 'حدد نقطة بيع قبل تصدير كشف محفظتها.',
        type: SnackType.warning,
      );
      return;
    }

    final actionRevision = ++_exportActionRevision;
    final criteriaSnapshot = criteria.value;
    bool isCurrentRequest() =>
        actionRevision == _exportActionRevision &&
        scopeRevision == _scopeRevision &&
        type == selectedType.value &&
        networkId == _networkId &&
        posId == _queryPosId &&
        identical(criteriaSnapshot, criteria.value);

    var succeeded = false;
    isExportActionRunning.value = true;
    try {
      await _beginActionLoading('جارٍ إرسال طلب تجهيز ملف التقرير...');
      final result = await requestExportUseCase(
        type: type,
        networkId: networkId,
        posId: posId,
        criteria: criteriaSnapshot,
      );
      if (!isCurrentRequest()) return;
      exportJob.value = result;
      succeeded = true;
    } on AppException catch (error) {
      if (isCurrentRequest()) {
        CustomSnackbar.show(
          title: 'تعذر طلب التصدير',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (isCurrentRequest()) {
        CustomSnackbar.show(
          title: 'تعذر طلب التصدير',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تعذر إرسال طلب تجهيز التقرير.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (isCurrentRequest()) isExportActionRunning.value = false;
      await _endActionLoading();
    }

    if (succeeded && isCurrentRequest()) {
      try {
        await CustomAnimationOverlay.showSuccess(
          message: 'تم استلام طلب التصدير وإرساله للمعالجة.',
        );
      } catch (_) {
        // The export job was accepted by the server.
      }
    }
  }

  Future<Uint8List?> generateSummaryPdfPreviewBytes() async {
    final type = selectedType.value;
    final data = summary.value;
    final pageProfileId = selectedPageProfileId;
    if (type == null ||
        data == null ||
        pageProfileId == null ||
        isPdfActionRunning.value ||
        !canExport) {
      return null;
    }

    isPdfActionRunning.value = true;
    try {
      return await OperationalReportDocumentService.instance.generateSummaryPdf(
        type: type,
        pageProfileId: pageProfileId,
        summary: data,
        organizationName: reportOrganizationName,
        logoUrl: reportLogoUrl,
        activeFilters: List<OperationalReportFilterDisplay>.of(
          activeFilterDisplays,
        ),
        scopeLabel: reportScopeLabel,
      );
    } catch (error) {
      CustomSnackbar.show(
        title: 'تعذر تجهيز معاينة PDF',
        message: error.toString(),
        type: SnackType.error,
      );
      return null;
    } finally {
      isPdfActionRunning.value = false;
    }
  }

  Future<void> exportSummaryPdf() async {
    final type = selectedType.value;
    final data = summary.value;
    final pageProfileId = selectedPageProfileId;
    if (type == null ||
        data == null ||
        pageProfileId == null ||
        isPdfActionRunning.value ||
        !canExport) {
      return;
    }

    final actionRevision = ++_documentActionRevision;
    final scopeRevision = _scopeRevision;
    final criteriaSnapshot = criteria.value;
    final presentationSnapshot = presentation.value;
    final organizationName = reportOrganizationName;
    final logoUrl = reportLogoUrl;
    final filters = List<OperationalReportFilterDisplay>.of(
      activeFilterDisplays,
    );
    final scopeLabel = reportScopeLabel;
    bool isCurrentAction() =>
        actionRevision == _documentActionRevision &&
        scopeRevision == _scopeRevision &&
        type == selectedType.value &&
        identical(criteriaSnapshot, criteria.value) &&
        identical(presentationSnapshot, presentation.value);

    isPdfActionRunning.value = true;
    try {
      await _beginActionLoading('جارٍ إنشاء ملف PDF للملخص...');
      await saveSummaryPdfUseCase(
        type: type,
        pageProfileId: pageProfileId,
        summary: data,
        organizationName: organizationName,
        logoUrl: logoUrl,
        activeFilters: filters,
        scopeLabel: scopeLabel,
      );
      if (isCurrentAction()) {
        CustomSnackbar.show(
          title: 'تم إنشاء ملخص PDF',
          message: 'حُفظ الملخص التنفيذي في مجلد Reports.',
          type: SnackType.success,
        );
      }
    } catch (error) {
      if (isCurrentAction()) {
        CustomSnackbar.show(
          title: 'تعذر إنشاء ملخص PDF',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تعذر إنشاء مستند ملخص التقرير.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (isCurrentAction()) isPdfActionRunning.value = false;

      await _endActionLoading();
    }
  }

  Future<void> exportDetailedPdf() async {
    final type = selectedType.value;
    final entry = selectedReportEntry;
    final summaryBefore = summary.value;
    final networkId = _networkId;
    final posId = _queryPosId;
    final criteriaSnapshot = criteria.value;
    final presentationSnapshot = presentation.value;
    final pageProfileId = selectedPageProfileId;

    if (type == null ||
        entry == null ||
        summaryBefore == null ||
        networkId == null ||
        pageProfileId == null ||
        !canExport ||
        isPdfActionRunning.value) {
      return;
    }

    if (presentationSnapshot.validateAgainst(entry.definition).isNotEmpty) {
      CustomSnackbar.show(
        title: 'إعدادات التقرير غير صالحة',
        message: 'راجع الأعمدة والترتيب والتجميع والقالب قبل إنشاء PDF.',
        type: SnackType.error,
      );
      return;
    }

    final documentRevision = ++_documentActionRevision;
    final scopeRevision = _scopeRevision;
    final organizationName = reportOrganizationName;
    final logoUrl = reportLogoUrl;
    final filtersSnapshot = List<OperationalReportFilterDisplay>.of(
      activeFilterDisplays,
    );
    final scopeSnapshot = reportScopeLabel;
    isPdfActionRunning.value = true;

    try {
      await _beginActionLoading('جارٍ تجهيز السجلات وإنشاء PDF التفصيلي...');
      final allRecords = await _loadAllRecordsForPdf(
        type: type,
        networkId: networkId,
        posId: posId,
        criteria: criteriaSnapshot,
        documentRevision: documentRevision,
      );

      if (documentRevision != _documentActionRevision ||
          scopeRevision != _scopeRevision ||
          selectedType.value != type ||
          _networkId != networkId ||
          _queryPosId != posId ||
          !identical(criteria.value, criteriaSnapshot) ||
          !identical(presentation.value, presentationSnapshot) ||
          !identical(summary.value, summaryBefore) ||
          selectedReportEntry?.definition.schemaVersion !=
              entry.definition.schemaVersion) {
        throw StateError(
          'تغيرت إعدادات التقرير أثناء التجهيز؛ لم يتم إنشاء مستند بإعدادات مختلطة.',
        );
      }

      final summaryAfter = await getSummaryUseCase(
        type: type,
        networkId: networkId,
        posId: posId,
        criteria: criteriaSnapshot,
      );
      if (documentRevision != _documentActionRevision ||
          scopeRevision != _scopeRevision ||
          selectedType.value != type ||
          _networkId != networkId ||
          _queryPosId != posId ||
          !identical(criteria.value, criteriaSnapshot) ||
          !identical(presentation.value, presentationSnapshot)) {
        throw StateError(
          'تغيرت إعدادات التقرير أثناء تجهيز PDF؛ أُوقف التصدير.',
        );
      }
      if (jsonEncode(summaryBefore.values) != jsonEncode(summaryAfter.values)) {
        throw StateError(
          'تغيرت نتائج التقرير أثناء تحميل الصفحات؛ أُوقف التصدير لضمان اتساق المستند.',
        );
      }

      final saved = await saveDetailedPdfUseCase(
        type: type,
        entry: entry,
        records: allRecords,
        presentation: presentationSnapshot,
        summary: summaryBefore,
        pageProfileId: pageProfileId,
        organizationName: organizationName,
        logoUrl: logoUrl,
        activeFilters: filtersSnapshot,
        scopeLabel: scopeSnapshot,
      );

      if (saved &&
          documentRevision == _documentActionRevision &&
          scopeRevision == _scopeRevision &&
          selectedType.value == type) {
        CustomSnackbar.show(
          title: 'تم إنشاء التقرير التفصيلي',
          message:
              'حُفظ ملف PDF شاملاً السجلات المطابقة وإعدادات العرض المحددة.',
          type: SnackType.success,
        );
      }
    } catch (error) {
      if (documentRevision != _documentActionRevision ||
          scopeRevision != _scopeRevision) {
        return;
      }
      final message = error is StateError
          ? error.toString().replaceFirst('Bad state: ', '')
          : AppException.sanitizeMessage(
              error,
              fallback: 'تعذر إنشاء التقرير التفصيلي بصيغة PDF.',
            );
      CustomSnackbar.show(
        title: 'تعذر إنشاء التقرير التفصيلي',
        message: message,
        type: SnackType.error,
      );
    } finally {
      if (documentRevision == _documentActionRevision &&
          scopeRevision == _scopeRevision) {
        isPdfActionRunning.value = false;
      }

      await _endActionLoading();
    }
  }

  Future<List<OperationalReportRecord>> _loadAllRecordsForPdf({
    required OperationalReportType type,
    required int networkId,
    required int? posId,
    required ReportCriteria criteria,
    required int documentRevision,
  }) async {
    const maxRows = 1500;
    final records = <OperationalReportRecord>[];
    final seenIds = <String>{};
    final seenCursors = <String>{};
    String? cursor;

    do {
      if (documentRevision != _documentActionRevision) {
        throw StateError(
          'تغيرت إعدادات التقرير أثناء تجهيز PDF؛ أُوقف التصدير.',
        );
      }
      final page = await getReportUseCase(
        type: type,
        networkId: networkId,
        posId: posId,
        criteria: criteria,
        cursor: cursor,
        perPage: 50,
      );
      if (documentRevision != _documentActionRevision) {
        throw StateError(
          'تغيرت إعدادات التقرير أثناء تجهيز PDF؛ أُوقف التصدير.',
        );
      }

      for (final record in page.items) {
        final identity = _reportRecordIdentity(record, type);
        if (!seenIds.add(identity)) {
          throw StateError(
            'أعاد الخادم سجلاً مكرراً أثناء تصدير PDF؛ أُوقف إنشاء المستند.',
          );
        }
        records.add(record);
        if (records.length > maxRows) {
          throw StateError(
            'يتجاوز التقرير الحد الآمن البالغ 1500 سجل لملف PDF؛ لم يتم إنشاء مستند جزئي.',
          );
        }
      }

      cursor = page.nextCursor?.trim();
      if (cursor != null && cursor.isEmpty) cursor = null;
      if (cursor != null && !seenCursors.add(cursor)) {
        throw StateError(
          'أعاد الخادم مؤشر صفحة مكرراً؛ أُوقف إنشاء التقرير لتجنب التكرار أو فقد السجلات.',
        );
      }
    } while (cursor != null);

    if (documentRevision != _documentActionRevision) {
      throw StateError('تغيرت إعدادات التقرير أثناء تجهيز PDF؛ أُوقف التصدير.');
    }
    final latestPage = await getReportUseCase(
      type: type,
      networkId: networkId,
      posId: posId,
      criteria: criteria,
      perPage: 1,
    );
    if (documentRevision != _documentActionRevision) {
      throw StateError('تغيرت إعدادات التقرير أثناء تجهيز PDF؛ أُوقف التصدير.');
    }
    final capturedLatest = records.isEmpty ? null : records.first;
    final currentLatest = latestPage.items.isEmpty
        ? null
        : latestPage.items.first;
    if (capturedLatest == null && currentLatest != null ||
        capturedLatest != null && currentLatest == null ||
        capturedLatest != null &&
            currentLatest != null &&
            (_reportRecordIdentity(capturedLatest, type) !=
                    _reportRecordIdentity(currentLatest, type) ||
                jsonEncode(capturedLatest.values) !=
                    jsonEncode(currentLatest.values))) {
      throw StateError(
        'تغيرت أحدث سجلات التقرير أثناء التجهيز؛ لم يتم إنشاء PDF غير متزامن.',
      );
    }

    return records;
  }

  Future<void> shareSummaryPdf() async {
    final type = selectedType.value;
    final data = summary.value;
    final pageProfileId = selectedPageProfileId;
    if (type == null ||
        data == null ||
        pageProfileId == null ||
        isPdfActionRunning.value ||
        !canExport) {
      return;
    }

    final actionRevision = ++_documentActionRevision;
    final scopeRevision = _scopeRevision;
    final criteriaSnapshot = criteria.value;
    final presentationSnapshot = presentation.value;
    final organizationName = reportOrganizationName;
    final logoUrl = reportLogoUrl;
    final filters = List<OperationalReportFilterDisplay>.of(
      activeFilterDisplays,
    );
    final scopeLabel = reportScopeLabel;
    bool isCurrentAction() =>
        actionRevision == _documentActionRevision &&
        scopeRevision == _scopeRevision &&
        type == selectedType.value &&
        identical(criteriaSnapshot, criteria.value) &&
        identical(presentationSnapshot, presentation.value);

    isPdfActionRunning.value = true;
    try {
      await _beginActionLoading('جارٍ تجهيز ملف PDF للمشاركة...');
      final shared = await shareSummaryPdfUseCase(
        type: type,
        pageProfileId: pageProfileId,
        summary: data,
        organizationName: organizationName,
        logoUrl: logoUrl,
        activeFilters: filters,
        scopeLabel: scopeLabel,
      );
      if (shared && isCurrentAction()) {
        CustomSnackbar.show(
          title: 'تم تجهيز المستند للمشاركة',
          message: 'تم إنشاء ملخص PDF وفتح نافذة المشاركة.',
          type: SnackType.success,
        );
      }
    } catch (error) {
      if (isCurrentAction()) {
        CustomSnackbar.show(
          title: 'تعذرت مشاركة الملخص',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تعذر إنشاء أو مشاركة مستند التقرير.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (isCurrentAction()) isPdfActionRunning.value = false;

      await _endActionLoading();
    }
  }

  Future<void> printSummaryPdf() async {
    final type = selectedType.value;
    final data = summary.value;
    final pageProfileId = selectedPageProfileId;
    if (type == null ||
        data == null ||
        pageProfileId == null ||
        isPdfActionRunning.value ||
        !canExport) {
      return;
    }

    final actionRevision = ++_documentActionRevision;
    final scopeRevision = _scopeRevision;
    final criteriaSnapshot = criteria.value;
    final presentationSnapshot = presentation.value;
    final organizationName = reportOrganizationName;
    final logoUrl = reportLogoUrl;
    final filters = List<OperationalReportFilterDisplay>.of(
      activeFilterDisplays,
    );
    final scopeLabel = reportScopeLabel;
    bool isCurrentAction() =>
        actionRevision == _documentActionRevision &&
        scopeRevision == _scopeRevision &&
        type == selectedType.value &&
        identical(criteriaSnapshot, criteria.value) &&
        identical(presentationSnapshot, presentation.value);

    isPdfActionRunning.value = true;
    try {
      await _beginActionLoading('جارٍ تجهيز التقرير للطباعة...');
      final printed = await printSummaryPdfUseCase(
        type: type,
        pageProfileId: pageProfileId,
        summary: data,
        organizationName: organizationName,
        logoUrl: logoUrl,
        activeFilters: filters,
        scopeLabel: scopeLabel,
      );
      if (printed && isCurrentAction()) {
        CustomSnackbar.show(
          title: 'تم فتح نافذة الطباعة',
          message: 'أُرسل ملخص التقرير إلى خدمة الطباعة.',
          type: SnackType.success,
        );
      }
    } catch (error) {
      if (isCurrentAction()) {
        CustomSnackbar.show(
          title: 'تعذرت طباعة الملخص',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تعذر إنشاء مستند التقرير للطباعة.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (isCurrentAction()) isPdfActionRunning.value = false;

      await _endActionLoading();
    }
  }

  Future<void> refreshExportStatus() async {
    final job = exportJob.value;
    if (job == null || isCheckingExport.value) return;

    final actionRevision = _exportActionRevision;
    final scopeRevision = _scopeRevision;
    bool isCurrentJob() =>
        actionRevision == _exportActionRevision &&
        scopeRevision == _scopeRevision &&
        exportJob.value?.exportId == job.exportId;
    isCheckingExport.value = true;

    try {
      await _beginActionLoading('جارٍ التحقق من حالة التصدير وتنزيل الملف...');
      final status = await getExportStatusUseCase(job.exportId);
      if (!isCurrentJob()) return;
      exportJob.value = status;

      if (status.isReady) {
        // Never pass a server-supplied absolute URL to the authenticated
        // Dio client. Build the download path from the trusted API route and
        // the opaque export identifier returned by this API.
        final url = ApiConstants.operationalReportExportDownload(
          status.exportId,
        );
        final bytes = await downloadExportUseCase(url);
        if (!isCurrentJob()) return;
        if (bytes == null || bytes.isEmpty) {
          throw const AppException('التصدير جاهز لكن تعذر تنزيل الملف.');
        }

        final type = selectedType.value;
        final fileName =
            'تقرير_${type?.wireValue ?? 'تشغيلي'}_${DateTime.now().millisecondsSinceEpoch}';
        final result = await FileExportService.instance.saveFile(
          bytes: bytes,
          fileName: fileName,
          extension: 'csv',
          folderName: 'Reports',
          namingStrategy: FileNamingStrategy.report,
          autoOpen: false,
          showFeedback: false,
        );
        if (!isCurrentJob()) return;
        if (!result.isSuccess) {
          throw AppException(result.errorMessage ?? 'تعذر حفظ ملف التقرير.');
        }
        CustomSnackbar.show(
          title: 'اكتمل تصدير التقرير',
          message: 'تم تنزيل ملف CSV إلى مجلد Reports.',
          type: SnackType.success,
        );
      } else if (status.isFailed) {
        CustomSnackbar.show(
          title: 'فشل تجهيز التقرير',
          message:
              status.failureCode ?? status.statusLabel ?? 'تعذر إنشاء الملف.',
          type: SnackType.error,
        );
      } else {
        CustomSnackbar.show(
          title: 'التقرير قيد التجهيز',
          message: status.statusLabel ?? 'لم يكتمل تجهيز الملف بعد.',
          type: SnackType.info,
        );
      }
    } catch (error) {
      if (isCurrentJob()) {
        CustomSnackbar.show(
          title: 'تعذر تحديث حالة التصدير',
          message: AppException.sanitizeMessage(
            error,
            fallback: 'تعذر التحقق من حالة ملف التقرير.',
          ),
          type: SnackType.error,
        );
      }
    } finally {
      if (isCurrentJob()) isCheckingExport.value = false;

      await _endActionLoading();
    }
  }
}
