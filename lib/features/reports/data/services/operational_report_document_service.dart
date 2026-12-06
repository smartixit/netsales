import 'package:netsales/features/reports/domain/entities/operational_report_filter_display.dart';

import 'dart:typed_data';

import 'package:document_engine/document_engine.dart';
import 'package:netsales/core/services/document_engine_pdf_service.dart';
import 'package:netsales/core/services/file_export_service.dart';
import 'package:netsales/core/presentation/reports/operational_report_chart_label_mapper.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_summary.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';
import 'package:printing/printing.dart';

/// Builds a branded executive PDF from server-calculated report aggregates.
/// Detailed row exports remain available through the server CSV export job.
class OperationalReportDocumentService {
  OperationalReportDocumentService._();

  static final OperationalReportDocumentService instance =
      OperationalReportDocumentService._();

  Future<Uint8List> generateSummaryPdf({
    required OperationalReportType type,
    required String pageProfileId,
    required OperationalReportSummary summary,
    required String organizationName,
    String? logoUrl,
    required List<OperationalReportFilterDisplay> activeFilters,
    String? scopeLabel,
    required ReportPresentationOptions presentation,
  }) async {
    final normalizedOrganization = _display(organizationName, 'NetSales');
    final branding = await DocumentEnginePdfService.instance.loadBranding(
      organizationName: normalizedOrganization,
      tagline: 'التقارير التشغيلية — NetSales',
      logoUrl: logoUrl,
    );
    final logoBytes = branding.logoBytes!;

    final pageProfile = _resolvePageProfile(pageProfileId);

    final generatedAt = DateTime.now();
    final snapshot = _buildSnapshot(
      type: type,
      summary: summary,
      organizationName: normalizedOrganization,
      activeFilters: activeFilters,
      scopeLabel: scopeLabel,
      generatedAt: generatedAt,
      presentation: presentation,
    );

    return DocumentEnginePdfService.instance.render(
      snapshot: snapshot,
      template: _template(type, presentation),
      options: DocumentRenderOptions(
        pageProfile: pageProfile,
        generatedAt: generatedAt,
        coverPage: true,
        coverTitle: 'التقرير التنفيذي',
        coverSubtitle: _reportTitle(summary, type),
        reportCategory: _hasText(scopeLabel)
            ? scopeLabel!.trim()
            : 'تقرير تنفيذي',
        reportReferenceCode: 'RPT-${type.wireValue.toUpperCase()}',
        coverMetadata: {
          'الجهة': normalizedOrganization,
          if (_hasText(scopeLabel)) 'النطاق': scopeLabel!.trim(),
          'تاريخ الإصدار': _date(generatedAt),
        },
        showPageNumbers: true,
        headerText: '$normalizedOrganization · ${_reportTitle(summary, type)}',
        footerText:
            'ملخص تنفيذي محسوب على كامل النتائج المطابقة للفلاتر المحددة',
        watermark: DocumentWatermark(
          imageBytes: logoBytes,
          opacity: 0.06,
          angleRadians: 0,
          widthFactor: 0.54,
          heightFactor: 0.42,
        ),
        branding: branding,
        maxPages: 20,
      ),
    );
  }

  Future<FileExportResult> exportAndSaveSummary({
    required OperationalReportType type,
    required String pageProfileId,
    required OperationalReportSummary summary,
    required String organizationName,
    String? logoUrl,
    required List<OperationalReportFilterDisplay> activeFilters,
    String? scopeLabel,
    required ReportPresentationOptions presentation,
  }) async {
    final bytes = await generateSummaryPdf(
      type: type,
      pageProfileId: pageProfileId,
      summary: summary,
      organizationName: organizationName,
      logoUrl: logoUrl,
      activeFilters: activeFilters,
      scopeLabel: scopeLabel,
      presentation: presentation,
    );
    return FileExportService.instance.saveFile(
      bytes: bytes,
      fileName: 'ملخص_${type.wireValue}',
      extension: 'pdf',
      folderName: 'Reports',
      namingStrategy: const FileNamingStrategy(appPrefix: 'NetSales_REP'),
      autoOpen: true,
      showFeedback: false,
    );
  }

  Future<bool> shareSummary({
    required OperationalReportType type,
    required String pageProfileId,
    required OperationalReportSummary summary,
    required String organizationName,
    String? logoUrl,
    required List<OperationalReportFilterDisplay> activeFilters,
    String? scopeLabel,
    required ReportPresentationOptions presentation,
  }) async {
    final bytes = await generateSummaryPdf(
      type: type,
      pageProfileId: pageProfileId,
      summary: summary,
      organizationName: organizationName,
      logoUrl: logoUrl,
      activeFilters: activeFilters,
      scopeLabel: scopeLabel,
      presentation: presentation,
    );
    return FileExportService.instance.shareBytes(
      bytes: bytes,
      fileName: 'ملخص_${type.wireValue}',
      extension: 'pdf',
      namingStrategy: const FileNamingStrategy(appPrefix: 'NetSales_REP'),
    );
  }

  Future<bool> printSummary({
    required OperationalReportType type,
    required String pageProfileId,
    required OperationalReportSummary summary,
    required String organizationName,
    String? logoUrl,
    required List<OperationalReportFilterDisplay> activeFilters,
    String? scopeLabel,
    required ReportPresentationOptions presentation,
  }) async {
    final bytes = await generateSummaryPdf(
      type: type,
      pageProfileId: pageProfileId,
      summary: summary,
      organizationName: organizationName,
      logoUrl: logoUrl,
      activeFilters: activeFilters,
      scopeLabel: scopeLabel,
      presentation: presentation,
    );
    return Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: 'ملخص_${type.wireValue}.pdf',
    );
  }

  DocumentPageProfile _resolvePageProfile(String pageProfileId) {
    return switch (pageProfileId) {
      'a4-portrait' => DocumentPageProfile.a4Portrait(
        marginTop: 38,
        marginRight: 36,
        marginBottom: 42,
        marginLeft: 36,
      ),
      'a4-landscape' => DocumentPageProfile.a4Landscape(
        marginTop: 34,
        marginRight: 34,
        marginBottom: 38,
        marginLeft: 34,
      ),
      _ => throw UnsupportedError(
        'ملف الصفحة غير مدعوم في محرك المستندات: $pageProfileId',
      ),
    };
  }

  DocumentSnapshot _buildSnapshot({
    required OperationalReportType type,
    required OperationalReportSummary summary,
    required String organizationName,
    required DateTime generatedAt,
    required List<OperationalReportFilterDisplay> activeFilters,
    String? scopeLabel,
    required ReportPresentationOptions presentation,
  }) {
    final metrics = presentation.includeMetrics
        ? summary.metrics
        : const <OperationalReportMetric>[];
    final requiresCurrency =
        (presentation.includeMetrics && summary.metrics.any((metric) => metric.isCurrency)) ||
        (presentation.includeCharts &&
            summary.chartSlots.any((slot) => slot.valueKey == 'amount'));
    final rawCurrencyCode = summary.values['currency_code'];
    String? currencyCode;

    if (requiresCurrency) {
      if (rawCurrencyCode is! String ||
          !RegExp(r'^[A-Z]{3}$').hasMatch(rawCurrencyCode.trim())) {
        throw StateError(
          'رمز العملة غير موجود أو غير صالح في استجابة التقرير.',
        );
      }
      currencyCode = rawCurrencyCode.trim();
    }

    final info = <DocumentInfoItem>[
      DocumentInfoItem(
        label: 'الجهة',
        value: DocumentTextValue(organizationName),
        direction: DocumentTextDirection.rightToLeft,
      ),
      DocumentInfoItem(
        label: 'نوع التقرير',
        value: DocumentTextValue(_reportTitle(summary, type)),
        direction: DocumentTextDirection.rightToLeft,
      ),
      if (_hasText(scopeLabel))
        DocumentInfoItem(
          label: 'نطاق البيانات',
          value: DocumentTextValue(scopeLabel!.trim()),
          direction: DocumentTextDirection.rightToLeft,
        ),
      DocumentInfoItem(
        label: 'تاريخ الإنشاء',
        value: DocumentTextValue(_date(generatedAt)),
        direction: DocumentTextDirection.leftToRight,
      ),
      for (final filter in activeFilters)
        DocumentInfoItem(
          label: filter.label,
          value: DocumentTextValue(filter.value),
          direction: DocumentTextDirection.rightToLeft,
        ),
    ];

    return DocumentSnapshot(
      metadata: DocumentMetadata(
        id: DocumentId(
          'netsales-operational-report-${type.wireValue}-${generatedAt.millisecondsSinceEpoch}',
        ),
        documentTypeId: DocumentTypeId('netsales.operational-report'),
        title: 'ملخص ${_reportTitle(summary, type)}',
        subtitle: 'تقرير تنفيذي صادر عن NetSales',
        reference: type.wireValue,
        locale: DocumentLocale(
          languageTag: presentation.languageTag ?? 'ar',
          direction: DocumentTextDirection.rightToLeft,
        ),
        createdAt: generatedAt,
      ),
      sections: [
        DocumentSection(
          id: 'operational-report-summary',
          title: 'ملخص التقرير',
          nodes: [
            DocumentHeading(
              text: 'ملخص تنفيذي — ${_reportTitle(summary, type)}',
              level: 1,
              direction: DocumentTextDirection.rightToLeft,
            ),
            DocumentStatusBanner(
              label: 'إجماليات محسوبة من الخادم',
              tone: DocumentStatusTone.success,
              detail:
                  'تشمل جميع السجلات المطابقة للفلاتر، وليس الصفحة الحالية فقط',
            ),
            DocumentInfoGrid(items: info, columns: 2, compact: true),
            if (summary.values['opening_balance_source'] == 'BACKFILLED')
              DocumentCallout(
                title: 'رصيد افتتاحي معاد بناؤه',
                body: 'تم اشتقاق الرصيد الافتتاحي عند ترحيل سجل المحفظة من الرصيد الحالي والحركات المتاحة آنذاك. هذه القيمة توثّق إعادة البناء ولا تعني وجود كشف تاريخي مستقل موثق قبل الترحيل.',
                tone: DocumentStatusTone.warning,
              ),
            if (presentation.includeMetrics) ...[
              DocumentHeading(
                text: 'المؤشرات والإجماليات',
                level: 2,
                direction: DocumentTextDirection.rightToLeft,
              ),
              if (metrics.isEmpty)
                DocumentCallout(
                  title: 'لا توجد مؤشرات',
                  body: 'لم يرسل الخادم مؤشرات قابلة للعرض لهذا التقرير.',
                  tone: DocumentStatusTone.neutral,
                )
              else
                DocumentMetricGrid(
                  columns: 3,
                  metrics: metrics.map(
                    (metric) => DocumentMetric(
                      label: metric.label,
                      value: DocumentTextValue(
                        metric.isCurrency
                            ? '${metric.value} ${currencyCode ?? ''}'
                            : metric.value,
                      ),
                      caption: metric.isCurrency ? 'قيمة محسوبة من الخادم' : null,
                    ),
                  ),
                ),
              if (metrics.any((metric) => metric.isCurrency))
                DocumentFinancialSummary(
                  title: 'ملخص القيم المالية',
                  lines: metrics
                      .where((metric) => metric.isCurrency)
                      .take(12)
                      .map(
                        (metric) => DocumentFinancialLine(
                          label: metric.label,
                          value: DocumentTextValue(
                            '${metric.value} ${currencyCode ?? ''}'.trim(),
                          ),
                        ),
                      ),
                ),
            ],
            if (presentation.includeCharts) ..._buildSummaryCharts(type, summary),
            DocumentDivider(),
            DocumentCallout(
              title: 'مرجع المستند',
              body:
                  'RPT-${type.wireValue.toUpperCase()}-${generatedAt.millisecondsSinceEpoch} مرجع تعريفي للمستند، وليس توقيعاً رقمياً أو إثبات اعتماد إلكتروني.',
              tone: DocumentStatusTone.info,
            ),
            DocumentCallout(
              title: 'نطاق هذا المستند',
              body: 'يعرض هذا المستند ملخصاً مجمعاً محسوباً على كامل النتائج المطابقة. لتصدير التفاصيل الكاملة لكل سجل استخدم ملف CSV من شاشة التقارير.',
              tone: DocumentStatusTone.info,
            ),
            const DocumentParagraph(
              text: 'تم نقل القيم المالية من استجابة الخادم كما هي، دون إعادة احتسابها أو تعديلها داخل التطبيق.',
              direction: DocumentTextDirection.rightToLeft,
            ),
          ],
        ),
      ],
    );
  }

  DocumentTemplateDefinition _template(
    OperationalReportType type,
    ReportPresentationOptions presentation,
  ) => DocumentTemplateDefinition(
        id: presentation.template?.id ??
            TemplateId('netsales.operational-report.${type.wireValue}.executive'),
        version: presentation.template?.version ??
            TemplateVersion(major: 1, minor: 0, patch: 0),
        documentTypeId: DocumentTypeId('netsales.operational-report'),
        displayName: 'NetSales Executive Operational Report',
        description: 'Official Arabic executive report summary',
        supportedLocaleTags: [presentation.languageTag ?? 'ar'],
        capabilities: TemplateCapabilities([
          TemplateCapability.pageNumbering,
          TemplateCapability.repeatingHeader,
          TemplateCapability.repeatingFooter,
          TemplateCapability.tables,
          TemplateCapability.metrics,
          TemplateCapability.charts,
          TemplateCapability.coverPage,
          TemplateCapability.watermark,
          TemplateCapability.portraitPage,
          TemplateCapability.landscapePage,
        ]),
        isDefault: true,
        layout: DocumentTemplateLayout.executive,
      );

  static List<DocumentNode> _buildSummaryCharts(
    OperationalReportType type,
    OperationalReportSummary summary,
  ) {
    final nodes = <DocumentNode>[];
    final chartValues = summary.charts;
    final rawCurrencyCode = summary.values['currency_code'];
    final currencyCode = rawCurrencyCode is String &&
            RegExp(r'^[A-Z]{3}$').hasMatch(rawCurrencyCode.trim())
        ? rawCurrencyCode.trim()
        : null;

    for (var index = 0; index < summary.chartSlots.length; index++) {
      final slot = summary.chartSlots[index];
      final rawPoints = chartValues[slot.id] ?? const <Map<String, dynamic>>[];
      if (slot.valueKey == 'amount' && currencyCode == null) continue;

      final points = <DocumentChartPoint>[];
      for (final raw in rawPoints) {
        final rawValue = raw[slot.valueKey];
        final value = rawValue is num
            ? rawValue.toDouble()
            : double.tryParse(rawValue?.toString() ?? '');
        final rawLabel = raw[slot.labelKey]?.toString().trim() ?? '';
        if (value == null || !value.isFinite || rawLabel.isEmpty) continue;
        points.add(
          DocumentChartPoint(
            label: OperationalReportChartLabelMapper.resolve(
              reportType: type.wireValue,
              rawValue: rawLabel,
            ),
            value: value,
            displayValue: rawValue.toString(),
          ),
        );
      }

      final chartType = switch (slot.chartType) {
        'line' => DocumentChartType.line,
        'pie' => DocumentChartType.pie,
        'donut' => DocumentChartType.donut,
        _ => DocumentChartType.bar,
      };
      final maxPoints =
          chartType == DocumentChartType.pie ||
              chartType == DocumentChartType.donut
          ? 12
          : 24;
      if (points.isEmpty ||
          points.length > maxPoints ||
          ((chartType == DocumentChartType.pie ||
                  chartType == DocumentChartType.donut) &&
              (points.any((point) => point.value < 0) ||
                  points.every((point) => point.value == 0)))) {
        continue;
      }

      final chartTitle = slot.valueKey == 'amount'
          ? '${slot.label} ($currencyCode)'
          : slot.label;
      if (nodes.isEmpty) {
        nodes.add(
          DocumentHeading(
            text: 'الرسوم البيانية التحليلية',
            level: 2,
            direction: DocumentTextDirection.rightToLeft,
          ),
        );
      }
      nodes.add(
        DocumentChart(
          title: chartTitle,
          type: chartType,
          series: [
            DocumentChartSeries(
              id: slot.id,
              label: chartTitle,
              color: index.isEven ? '059669' : '0D9488',
              points: points,
            ),
          ],
        ),
      );
    }
    return nodes;
  }


  static String _reportTitle(
    OperationalReportSummary summary,
    OperationalReportType type,
  ) {
    final value = summary.reportTitle.trim();
    return value.isEmpty ? type.wireValue : value;
  }

  static bool _hasText(String? value) =>
      value != null && value.trim().isNotEmpty;

  static String _display(String? value, [String fallback = '—']) {
    final normalized = value?.trim();
    return normalized == null || normalized.isEmpty ? fallback : normalized;
  }

  static String _date(DateTime value) =>
      value.toIso8601String().replaceFirst('T', ' ').substring(0, 19);
}
