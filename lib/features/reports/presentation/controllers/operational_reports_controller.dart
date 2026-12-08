import 'dart:async';
import 'dart:convert';

import 'package:netsales/features/reports/domain/entities/operational_report_filter_display.dart';

import 'package:flutter/material.dart';
import 'package:document_engine/document_engine.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/api_constants.dart';
import 'package:netsales/core/exceptions/app_exception.dart';
import 'package:netsales/core/models/paginated_list.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/features/commercial/domain/usecases/get_network_pos_list_use_case.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_export.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_document_preview.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_limits.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_catalog.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_record.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_summary.dart';
import 'package:netsales/features/reports/domain/usecases/operational_report_use_cases.dart';
import 'package:netsales/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales/widgets/toasts/custom_snackbar.dart';

class OperationalReportsController extends GetxController {
  OperationalReportsController({
    this.lockedReportType,
    required this.getReportCatalogUseCase,
    required this.getReportUseCase,
    required this.getSummaryUseCase,
    required this.generateSummaryDocumentPreviewUseCase,
    required this.requestExportUseCase,
    required this.getExportStatusUseCase,
    required this.downloadExportUseCase,
    required this.saveExportFileUseCase,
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

  final OperationalReportType? lockedReportType;

  final GetOperationalReportCatalogUseCase getReportCatalogUseCase;
  final GetOperationalReportUseCase getReportUseCase;
  final Rxn<OperationalReportCatalog> catalog = Rxn<OperationalReportCatalog>();
  final isLoadingCatalog = false.obs;
  final catalogError = RxnString();
  final Rx<ReportCriteria> criteria = ReportCriteria().obs;
  final Rx<ReportPresentationOptions> presentation =
      ReportPresentationOptions().obs;

  /// إشارة تفاعلية لنطاق الشبكة المهيأ حالياً، تتيح لواجهة التقارير
  /// التفاعل مع تغيّر النطاق دون الاعتماد على حقول غير تفاعلية.
  final scopeNetworkId = RxnInt();
  final GetOperationalReportSummaryUseCase getSummaryUseCase;
  final GenerateOperationalReportSummaryDocumentPreviewUseCase
  generateSummaryDocumentPreviewUseCase;
  final RequestOperationalReportExportUseCase requestExportUseCase;
  final GetOperationalReportExportStatusUseCase getExportStatusUseCase;
  final DownloadOperationalReportExportUseCase downloadExportUseCase;
  final SaveOperationalReportCsvFileUseCase saveExportFileUseCase;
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
  final hasMorePosOptions = false.obs;
  final isPosContextExpanded = false.obs;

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
  Timer? _exportStatusTimer;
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
  OperationalReportDocumentPreview? _summaryDocumentPreview;
  OperationalReportType? _summaryDocumentPreviewType;
  ReportDefinition? _summaryDocumentPreviewDefinition;
  OperationalReportSummary? _summaryDocumentPreviewSummary;
  ReportCriteria? _summaryDocumentPreviewCriteria;
  ReportPresentationOptions? _summaryDocumentPreviewPresentation;
  String? _summaryDocumentPreviewPageProfileId;
  String? _summaryDocumentPreviewOrganizationName;
  String? _summaryDocumentPreviewLogoUrl;
  int? _summaryDocumentPreviewScopeRevision;
  String? _summaryDocumentPreviewContentFingerprint;

  bool get hasMore => nextCursor.value?.trim().isNotEmpty ?? false;
  bool get hasMorePos => posCursor.value?.trim().isNotEmpty ?? false;
  bool get hasNetworkScope => scopeNetworkId.value != null;
  bool get hasPosScope => _workspacePosId != null;
  bool get canSelectPosForReport =>
      _isNetworkWorkspace &&
      selectedReportEntry?.access.supportedScopes.contains('pos') == true &&
      selectedReportEntry?.access.posSelection != 'forbidden';
  bool get isPosSelectionRequired =>
      canSelectPosForReport &&
      selectedReportEntry?.access.posSelection == 'required';
  String get posSearchQuery => _posSearchQuery;
  String get selectedPosDisplayName {
    final id = selectedPosId.value;
    if (id == null) return 'جميع نقاط البيع';
    final link = posOptions.firstWhereOrNull((item) => item.posId == id);
    return link?.displayPosName ?? 'نقطة بيع #$id';
  }

  String get reportOrganizationName {
    final value = _organizationName?.trim();
    return value == null || value.isEmpty ? 'NetSales' : value;
  }

  String? get reportLogoUrl => _logoUrl;

  String get reportCurrencyCode {
    final raw = summary.value?.values['currency_code'];
    if (raw is! String) return '';
    final normalized = raw.trim();
    return RegExp(r'^[A-Z]{3}$').hasMatch(normalized) ? normalized : '';
  }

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

  bool get isReportTypeLocked => lockedReportType != null;

  List<OperationalReportType> get availableTypes {
    final catalogTypes =
        catalog.value?.availableTypes ?? const <OperationalReportType>[];
    final lockedType = lockedReportType;
    if (lockedType == null) return catalogTypes;
    return catalogTypes
        .where((type) => type == lockedType)
        .toList(growable: false);
  }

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
        : null;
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

    isLoadingCatalog.value = true;
    catalogError.value = null;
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
    } catch (error) {
      if (scopeRevision == _scopeRevision && networkId == _networkId) {
        catalog.value = null;
        catalogError.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل كتالوج التقارير.',
        );
      }
      rethrow;
    } finally {
      if (scopeRevision == _scopeRevision) {
        isLoadingCatalog.value = false;
      }
    }
  }

  Future<void> retryReportCatalog() async {
    final revision = _scopeRevision;
    try {
      final loaded = await _loadReportCatalog(scopeRevision: revision);
      if (!loaded || revision != _scopeRevision) return;
      final types = availableTypes;
      if (types.isEmpty) {
        selectedType.value = null;
        return;
      }
      final currentType = selectedType.value;
      selectedType.value = types.contains(currentType)
          ? currentType
          : types.first;
      await loadReport(refresh: true);
      if (revision == _scopeRevision) await loadSavedPresets();
    } catch (_) {
      // catalogError carries the server-safe message for the retry state.
    }
  }

  void _invalidateExportActions() {
    ++_exportActionRevision;
    ++_documentActionRevision;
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
    scopeNetworkId.value = networkId;
    _workspacePosId = posId;
    _isNetworkWorkspace = isNetworkWorkspace;
    _organizationName = organizationName;
    _logoUrl = logoUrl;
    _criteriaDebounce?.cancel();
    _criteriaDebounce = null;
    ++_requestRevision;
    ++_posRevision;
    _invalidateExportActions();
    isExportActionRunning.value = false;
    _exportStatusTimer?.cancel();
    _exportStatusTimer = null;
    exportJob.value = null;
    isCheckingExport.value = false;
    isPosContextExpanded.value = false;
    catalogError.value = null;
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
      hasMorePosOptions.value = false;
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
    _exportStatusTimer?.cancel();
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
    if (lockedReportType != null && type != lockedReportType) return;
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
    await loadReport(refresh: true);
    await loadSavedPresets();
  }

  Future<void> selectPos(int? posId) async {
    if (selectedPosId.value == posId) {
      isPosContextExpanded.value = false;
      return;
    }
    selectedPosId.value = posId;
    isPosContextExpanded.value = false;
    _invalidateExportActions();
    await loadReport(refresh: true);
    await loadSavedPresets();
  }

  void togglePosContextExpansion() {
    isPosContextExpanded.toggle();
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
    var successMessage = '';
    isSavingPreset.value = true;
    try {
      await _beginActionLoading('جارٍ حفظ إعداد التقرير...');
      final existing = savedPresets.firstWhereOrNull(
        (item) => item.name.toLowerCase() == normalizedName.toLowerCase(),
      );
      final operationResult = existing == null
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

      final saved = operationResult.data;
      savedPresets.removeWhere((item) => item.id == saved.id);
      savedPresets.insert(0, saved);
      succeeded = true;
      successMessage = operationResult.message;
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

    if (succeeded && isCurrentScope() && successMessage.trim().isNotEmpty) {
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
    var successMessage = '';
    isDeletingPreset.value = true;
    try {
      await _beginActionLoading('جارٍ حذف الإعداد المحفوظ...');
      final operationResult = await deletePresetUseCase(
        presetId: preset.id,
        type: type,
        networkId: networkId,
        posId: posId,
      );
      if (isCurrentScope()) {
        savedPresets.removeWhere((item) => item.id == preset.id);
        succeeded = true;
        successMessage = operationResult.message;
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

    if (succeeded && isCurrentScope() && successMessage.trim().isNotEmpty) {
      try {
        await CustomAnimationOverlay.showSuccess(message: successMessage);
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
      hasMorePosOptions.value = false;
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
      hasMorePosOptions.value = result.nextCursor?.trim().isNotEmpty ?? false;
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
        summaryError.value = message;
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
        exportJob.value?.isPending == true ||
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
    bool isCurrentScope() =>
        scopeRevision == _scopeRevision && networkId == _networkId;

    var acceptedJob = false;
    OperationalReportExport? accepted;
    isExportActionRunning.value = true;
    try {
      await _beginActionLoading('جارٍ إرسال طلب تجهيز ملف التقرير...');
      final result = await requestExportUseCase(
        type: type,
        networkId: networkId,
        posId: posId,
        criteria: criteriaSnapshot,
      );
      if (!isCurrentScope()) return;
      accepted = result.copyWith(
        reportType: type.wireValue,
        reportTypeLabel: reportLabel(type),
      );
      exportJob.value = accepted;
      acceptedJob = true;
    } on AppException catch (error) {
      if (isCurrentScope() && actionRevision == _exportActionRevision) {
        CustomSnackbar.show(
          title: 'تعذر طلب التصدير',
          message: error.message,
          type: SnackType.error,
        );
      }
    } catch (error) {
      if (isCurrentScope() && actionRevision == _exportActionRevision) {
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
      if (isCurrentScope()) isExportActionRunning.value = false;
      await _endActionLoading();
    }

    if (acceptedJob && isCurrentScope() && accepted != null) {
      _scheduleExportStatusPolling();
      final message = accepted.operationMessage?.trim();
      if (message != null && message.isNotEmpty) {
        try {
          await CustomAnimationOverlay.showSuccess(message: message);
        } catch (_) {
          // The export request was accepted by the server.
        }
      }
    }
  }

  void _scheduleExportStatusPolling() {
    _exportStatusTimer?.cancel();
    if (exportJob.value?.isPending != true) return;
    _exportStatusTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (exportJob.value?.isPending != true) {
        _exportStatusTimer?.cancel();
        _exportStatusTimer = null;
        return;
      }
      unawaited(refreshExportStatus(silent: true));
    });
  }

  String _summaryPreviewContentFingerprint({
    required List<OperationalReportFilterDisplay> activeFilters,
    required String? scopeLabel,
  }) => jsonEncode({
    'scopeLabel': scopeLabel,
    'filters': activeFilters
        .map(
          (filter) => {
            'id': filter.id,
            'label': filter.label,
            'value': filter.value,
          },
        )
        .toList(growable: false),
  });

  bool _isCurrentSummaryDocumentPreview(
    OperationalReportDocumentPreview preview,
  ) {
    final type = selectedType.value;
    final definition = selectedReportEntry?.definition;
    final data = summary.value;
    final pageProfileId = selectedPageProfileId;
    if (type == null || definition == null || data == null) return false;

    final contentFingerprint = _summaryPreviewContentFingerprint(
      activeFilters: activeFilterDisplays,
      scopeLabel: reportScopeLabel,
    );
    return identical(preview, _summaryDocumentPreview) &&
        _summaryDocumentPreviewType == type &&
        identical(_summaryDocumentPreviewDefinition, definition) &&
        identical(_summaryDocumentPreviewSummary, data) &&
        identical(_summaryDocumentPreviewCriteria, criteria.value) &&
        identical(_summaryDocumentPreviewPresentation, presentation.value) &&
        _summaryDocumentPreviewPageProfileId == pageProfileId &&
        _summaryDocumentPreviewOrganizationName == reportOrganizationName &&
        _summaryDocumentPreviewLogoUrl == reportLogoUrl &&
        _summaryDocumentPreviewScopeRevision == _scopeRevision &&
        _summaryDocumentPreviewContentFingerprint == contentFingerprint;
  }

  Future<OperationalReportDocumentPreview> _resolveSummaryDocumentPreview({
    required OperationalReportType type,
    required ReportDefinition definition,
    required String pageProfileId,
    required OperationalReportSummary summary,
    required ReportCriteria criteria,
    required ReportPresentationOptions presentation,
    required String organizationName,
    required String? logoUrl,
    required List<OperationalReportFilterDisplay> activeFilters,
    required String? scopeLabel,
    required int scopeRevision,
  }) async {
    final contentFingerprint = _summaryPreviewContentFingerprint(
      activeFilters: activeFilters,
      scopeLabel: scopeLabel,
    );
    final cached = _summaryDocumentPreview;
    final isCachedPreviewCurrent =
        cached != null &&
        _summaryDocumentPreviewType == type &&
        identical(_summaryDocumentPreviewDefinition, definition) &&
        identical(_summaryDocumentPreviewSummary, summary) &&
        identical(_summaryDocumentPreviewCriteria, criteria) &&
        identical(_summaryDocumentPreviewPresentation, presentation) &&
        _summaryDocumentPreviewPageProfileId == pageProfileId &&
        _summaryDocumentPreviewOrganizationName == organizationName &&
        _summaryDocumentPreviewLogoUrl == logoUrl &&
        _summaryDocumentPreviewScopeRevision == scopeRevision &&
        _summaryDocumentPreviewContentFingerprint == contentFingerprint;
    if (isCachedPreviewCurrent) return cached;

    final preview = await generateSummaryDocumentPreviewUseCase(
      definition: definition,
      type: type,
      pageProfileId: pageProfileId,
      summary: summary,
      organizationName: organizationName,
      logoUrl: logoUrl,
      activeFilters: activeFilters,
      scopeLabel: scopeLabel,
      presentation: presentation,
    );

    if (scopeRevision != _scopeRevision ||
        type != selectedType.value ||
        !identical(definition, selectedReportEntry?.definition) ||
        !identical(summary, this.summary.value) ||
        !identical(criteria, this.criteria.value) ||
        !identical(presentation, this.presentation.value)) {
      throw StateError(
        'تغيرت بيانات التقرير أو إعداداته أثناء تجهيز المستند؛ لم يتم اعتماد النسخة القديمة.',
      );
    }

    _summaryDocumentPreview = preview;
    _summaryDocumentPreviewType = type;
    _summaryDocumentPreviewDefinition = definition;
    _summaryDocumentPreviewSummary = summary;
    _summaryDocumentPreviewCriteria = criteria;
    _summaryDocumentPreviewPresentation = presentation;
    _summaryDocumentPreviewPageProfileId = pageProfileId;
    _summaryDocumentPreviewOrganizationName = organizationName;
    _summaryDocumentPreviewLogoUrl = logoUrl;
    _summaryDocumentPreviewScopeRevision = scopeRevision;
    _summaryDocumentPreviewContentFingerprint = contentFingerprint;
    return preview;
  }

  Future<OperationalReportDocumentPreview?>
  generateSummaryDocumentPreview() async {
    final type = selectedType.value;
    final entry = selectedReportEntry;
    final data = summary.value;
    final pageProfileId = selectedPageProfileId;
    final criteriaSnapshot = criteria.value;
    final presentationSnapshot = presentation.value;
    if (type == null ||
        entry == null ||
        data == null ||
        !canExport ||
        isPdfActionRunning.value) {
      return null;
    }
    if (pageProfileId == null ||
        presentationSnapshot.template == null ||
        presentationSnapshot.languageTag == null) {
      CustomSnackbar.show(
        title: 'إعداد المستند غير مكتمل',
        message: 'اختر قالب التقرير وإصداره ولغته وحجم الصفحة قبل المعاينة.',
        type: SnackType.warning,
      );
      return null;
    }

    final scopeRevision = _scopeRevision;
    final organizationName = reportOrganizationName;
    final logoUrl = reportLogoUrl;
    final filters = List<OperationalReportFilterDisplay>.of(
      activeFilterDisplays,
    );
    final scopeLabel = reportScopeLabel;
    isPdfActionRunning.value = true;
    try {
      return await _resolveSummaryDocumentPreview(
        type: type,
        definition: entry.definition,
        pageProfileId: pageProfileId,
        summary: data,
        criteria: criteriaSnapshot,
        presentation: presentationSnapshot,
        organizationName: organizationName,
        logoUrl: logoUrl,
        activeFilters: filters,
        scopeLabel: scopeLabel,
        scopeRevision: scopeRevision,
      );
    } catch (error) {
      CustomSnackbar.show(
        title: 'تعذر تجهيز معاينة PDF',
        message: AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تجهيز معاينة التقرير.',
        ),
        type: SnackType.error,
      );
      return null;
    } finally {
      isPdfActionRunning.value = false;
    }
  }

  Future<void> exportSummaryPdf({
    OperationalReportDocumentPreview? preview,
  }) async {
    final type = selectedType.value;
    final data = summary.value;
    final pageProfileId = selectedPageProfileId;
    final definition = selectedReportEntry?.definition;
    if (type == null ||
        data == null ||
        pageProfileId == null ||
        isPdfActionRunning.value ||
        !canExport ||
        definition == null) {
      return;
    }
    if (preview != null && !_isCurrentSummaryDocumentPreview(preview)) {
      CustomSnackbar.show(
        title: 'المعاينة لم تعد صالحة',
        message: 'تغيرت إعدادات التقرير بعد المعاينة؛ أعد فتح المعاينة قبل تنفيذ الإجراء.',
        type: SnackType.warning,
      );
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

    var succeeded = false;
    isPdfActionRunning.value = true;
    try {
      await _beginActionLoading('جارٍ إنشاء ملف PDF للملخص...');
      final resolvedPreview =
          preview ??
          await _resolveSummaryDocumentPreview(
            type: type,
            definition: definition,
            pageProfileId: pageProfileId,
            summary: data,
            criteria: criteriaSnapshot,
            presentation: presentationSnapshot,
            organizationName: organizationName,
            logoUrl: logoUrl,
            activeFilters: filters,
            scopeLabel: scopeLabel,
            scopeRevision: scopeRevision,
          );
      await saveSummaryPdfUseCase(
        artifact: resolvedPreview.artifact,
        fileName: 'ملخص_${type.wireValue}',
      );
      if (isCurrentAction()) succeeded = true;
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

    if (succeeded && isCurrentAction()) {
      try {
        await CustomAnimationOverlay.showSuccess(
          message: 'حُفظ الملخص التنفيذي في مجلد Reports.',
        );
      } catch (_) {
        // The PDF was saved; a presentation failure does not change the result.
      }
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

    final reportedRowCount = summaryBefore.values['record_count'];
    if (reportedRowCount is num &&
        reportedRowCount > OperationalReportLimits.maxDetailedPdfRows) {
      CustomSnackbar.show(
        title: 'التقرير يتجاوز حد PDF التفصيلي',
        message:
            'يحتوي التقرير على $reportedRowCount سجلاً. الحد الأقصى لمستند PDF هو ${OperationalReportLimits.maxDetailedPdfRows} سجل؛ استخدم تصدير CSV للتفاصيل الكاملة.',
        type: SnackType.warning,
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
    var succeeded = false;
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
        succeeded = true;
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

    if (succeeded &&
        documentRevision == _documentActionRevision &&
        scopeRevision == _scopeRevision &&
        selectedType.value == type) {
      try {
        await CustomAnimationOverlay.showSuccess(
          message:
              'حُفظ ملف PDF شاملاً السجلات المطابقة وإعدادات العرض المحددة.',
        );
      } catch (_) {
        // The PDF was saved; a presentation failure does not change the result.
      }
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

  Future<void> shareSummaryPdf({
    OperationalReportDocumentPreview? preview,
  }) async {
    final type = selectedType.value;
    final data = summary.value;
    final pageProfileId = selectedPageProfileId;
    final definition = selectedReportEntry?.definition;
    if (type == null ||
        data == null ||
        pageProfileId == null ||
        isPdfActionRunning.value ||
        !canExport ||
        definition == null) {
      return;
    }
    if (preview != null && !_isCurrentSummaryDocumentPreview(preview)) {
      CustomSnackbar.show(
        title: 'المعاينة لم تعد صالحة',
        message: 'تغيرت إعدادات التقرير بعد المعاينة؛ أعد فتح المعاينة قبل تنفيذ الإجراء.',
        type: SnackType.warning,
      );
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

    var succeeded = false;
    isPdfActionRunning.value = true;
    try {
      await _beginActionLoading('جارٍ تجهيز ملف PDF للمشاركة...');
      final resolvedPreview =
          preview ??
          await _resolveSummaryDocumentPreview(
            type: type,
            definition: definition,
            pageProfileId: pageProfileId,
            summary: data,
            criteria: criteriaSnapshot,
            presentation: presentationSnapshot,
            organizationName: organizationName,
            logoUrl: logoUrl,
            activeFilters: filters,
            scopeLabel: scopeLabel,
            scopeRevision: scopeRevision,
          );
      final shared = await shareSummaryPdfUseCase(
        artifact: resolvedPreview.artifact,
        fileName: 'ملخص_${type.wireValue}',
      );
      if (shared && isCurrentAction()) succeeded = true;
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

    if (succeeded && isCurrentAction()) {
      try {
        await CustomAnimationOverlay.showSuccess(
          message: 'تم إنشاء ملخص PDF وفتح نافذة المشاركة.',
        );
      } catch (_) {
        // Share completed; a presentation failure does not reverse the action.
      }
    }
  }

  Future<void> printSummaryPdf({
    OperationalReportDocumentPreview? preview,
  }) async {
    final type = selectedType.value;
    final data = summary.value;
    final pageProfileId = selectedPageProfileId;
    final definition = selectedReportEntry?.definition;
    if (type == null ||
        data == null ||
        pageProfileId == null ||
        isPdfActionRunning.value ||
        !canExport ||
        definition == null) {
      return;
    }
    if (preview != null && !_isCurrentSummaryDocumentPreview(preview)) {
      CustomSnackbar.show(
        title: 'المعاينة لم تعد صالحة',
        message: 'تغيرت إعدادات التقرير بعد المعاينة؛ أعد فتح المعاينة قبل تنفيذ الإجراء.',
        type: SnackType.warning,
      );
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

    var succeeded = false;
    isPdfActionRunning.value = true;
    try {
      await _beginActionLoading('جارٍ تجهيز التقرير للطباعة...');
      final resolvedPreview =
          preview ??
          await _resolveSummaryDocumentPreview(
            type: type,
            definition: definition,
            pageProfileId: pageProfileId,
            summary: data,
            criteria: criteriaSnapshot,
            presentation: presentationSnapshot,
            organizationName: organizationName,
            logoUrl: logoUrl,
            activeFilters: filters,
            scopeLabel: scopeLabel,
            scopeRevision: scopeRevision,
          );
      final printed = await printSummaryPdfUseCase(
        artifact: resolvedPreview.artifact,
        fileName: 'ملخص_${type.wireValue}',
      );
      if (printed && isCurrentAction()) succeeded = true;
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

    if (succeeded && isCurrentAction()) {
      try {
        await CustomAnimationOverlay.showSuccess(
          message: 'أُرسل ملخص التقرير إلى خدمة الطباعة.',
        );
      } catch (_) {
        // Print handoff completed; a presentation failure does not reverse it.
      }
    }
  }

  Future<void> refreshExportStatus({bool silent = false}) async {
    final job = exportJob.value;
    if (job == null || isCheckingExport.value) return;

    final scopeRevision = _scopeRevision;
    bool isCurrentJob() =>
        scopeRevision == _scopeRevision &&
        exportJob.value?.exportId == job.exportId;
    isCheckingExport.value = true;

    try {
      final status = await getExportStatusUseCase(job.exportId);
      if (!isCurrentJob()) return;
      final updatedStatus = status.copyWith(
        reportType: status.reportType ?? job.reportType,
        reportTypeLabel: status.reportTypeLabel ?? job.reportTypeLabel,
        isDownloaded: job.isDownloaded,
      );
      exportJob.value = updatedStatus;

      if (updatedStatus.isReady) {
        _exportStatusTimer?.cancel();
        _exportStatusTimer = null;
        if (job.isDownloaded && silent) return;

        final url = ApiConstants.operationalReportExportDownload(
          updatedStatus.exportId,
        );
        final bytes = await downloadExportUseCase(url);
        if (!isCurrentJob()) return;
        if (bytes == null || bytes.isEmpty) {
          throw const AppException('التصدير جاهز لكن تعذر تنزيل الملف.');
        }

        final fileType =
            updatedStatus.reportType ??
            selectedType.value?.wireValue ??
            'operational';
        final result = await saveExportFileUseCase(
          bytes: bytes,
          fileName:
              'تقرير_${fileType}_${DateTime.now().millisecondsSinceEpoch}',
        );
        if (!isCurrentJob()) return;
        if (!result.isSuccess) {
          throw AppException(result.errorMessage ?? 'تعذر حفظ ملف التقرير.');
        }
        exportJob.value = updatedStatus.copyWith(isDownloaded: true);
        CustomSnackbar.show(
          title: 'اكتمل تصدير التقرير',
          message: 'تم تنزيل ملف CSV إلى مجلد Reports.',
          type: SnackType.success,
        );
      } else if (updatedStatus.isFailed) {
        _exportStatusTimer?.cancel();
        _exportStatusTimer = null;
        if (!silent) {
          CustomSnackbar.show(
            title: 'فشل تجهيز التقرير',
            message:
                updatedStatus.failureCode ??
                updatedStatus.statusLabel ??
                'تعذر إنشاء الملف.',
            type: SnackType.error,
          );
        }
      } else if (updatedStatus.isExpired) {
        _exportStatusTimer?.cancel();
        _exportStatusTimer = null;
        if (!silent) {
          CustomSnackbar.show(
            title: 'انتهت صلاحية ملف التقرير',
            message: updatedStatus.statusLabel ?? 'انتهت صلاحية ملف التصدير.',
            type: SnackType.warning,
          );
        }
      } else {
        _scheduleExportStatusPolling();
        if (!silent) {
          CustomSnackbar.show(
            title: 'التقرير قيد التجهيز',
            message: updatedStatus.statusLabel ?? 'لم يكتمل تجهيز الملف بعد.',
            type: SnackType.info,
          );
        }
      }
    } catch (error) {
      if (isCurrentJob() && !silent) {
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
    }
  }
}
