
import 'package:document_engine/document_engine.dart';
import 'package:netsales/core/services/document_engine_pdf_service.dart';
import 'package:netsales/core/services/file_export_service.dart';
import 'package:netsales/core/presentation/reports/operational_report_chart_label_mapper.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_catalog.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_filter_display.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_record.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_summary.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_limits.dart';
import 'package:netsales/features/reports/data/services/operational_report_document_template_registry.dart';

/// Renders a complete server-sourced report using ReportConfigurationStudio choices.
/// This renderer never derives financial totals or balances.
class DetailedOperationalReportDocumentService {
  DetailedOperationalReportDocumentService._();
  static final DetailedOperationalReportDocumentService instance =
      DetailedOperationalReportDocumentService._();

  static const int maxRows = OperationalReportLimits.maxDetailedPdfRows;
  static const int maxVisibleColumns =
      OperationalReportLimits.maxDetailedPdfVisibleColumns;
  static const int maxGroups = OperationalReportLimits.maxDetailedPdfGroups;

  Future<FileExportResult> exportAndSave({
    required OperationalReportType type,
    required OperationalReportCatalogEntry entry,
    required List<OperationalReportRecord> records,
    required ReportPresentationOptions presentation,
    required OperationalReportSummary summary,
    required String pageProfileId,
    required String organizationName,
    String? logoUrl,
    required List<OperationalReportFilterDisplay> activeFilters,
    String? scopeLabel,
  }) async {
    final definition = entry.definition;
    if (presentation.validateAgainst(definition).isNotEmpty) {
      throw StateError('إعدادات عرض التقرير لا تطابق تعريف التقرير الحالي.');
    }
    if (records.length > maxRows) {
      throw StateError(
        'يتجاوز التقرير الحد الآمن لتوليد PDF؛ لم يتم إنشاء مستند جزئي.',
      );
    }
    if (!definition.pageProfileIds.contains(pageProfileId)) {
      throw StateError('حجم الصفحة المحدد غير مسموح لهذا التقرير.');
    }

    final visibleIds = presentation.visibleColumnIds.isEmpty
        ? definition.columns
              .where((column) => column.visibleByDefault)
              .map((column) => column.id)
              .toSet()
        : presentation.visibleColumnIds.toSet();
    final visibleColumns = definition.columns
        .where((column) => visibleIds.contains(column.id))
        .toList(growable: false);
    if (visibleColumns.isEmpty || visibleColumns.length > maxVisibleColumns) {
      throw StateError(
        'يجب اختيار عمود واحد على الأقل، وبحد أقصى 12 عموداً لملف PDF.',
      );
    }

    final sortedRecords = _sortRecords(records, presentation.sorts);
    final groups = _groupRecords(sortedRecords, presentation.groupByFieldId);
    if (groups.length > maxGroups) {
      throw StateError(
        'عدد مجموعات التقرير يتجاوز الحد الآمن للقالب؛ ألغِ التجميع أو اختر حقلاً أقل تنوعاً.',
      );
    }

    final currencyCode = _currencyCode(summary);
    final generatedAt = DateTime.now();
    final organization = organizationName.trim().isEmpty
        ? 'NetSales'
        : organizationName.trim();
    final branding = await DocumentEnginePdfService.instance.loadBranding(
      organizationName: organization,
      tagline: 'التقارير التشغيلية — NetSales',
      logoUrl: logoUrl,
    );
    final logoBytes = branding.logoBytes!;

    final info = <DocumentInfoItem>[
      DocumentInfoItem(
        label: 'الجهة',
        value: DocumentTextValue(organization),
        direction: DocumentTextDirection.rightToLeft,
      ),
      DocumentInfoItem(
        label: 'التقرير',
        value: DocumentTextValue(entry.label),
        direction: DocumentTextDirection.rightToLeft,
      ),
      if (scopeLabel != null && scopeLabel.trim().isNotEmpty)
        DocumentInfoItem(
          label: 'نطاق البيانات',
          value: DocumentTextValue(scopeLabel.trim()),
          direction: DocumentTextDirection.rightToLeft,
        ),
      if (currencyCode != null)
        DocumentInfoItem(
          label: 'العملة',
          value: DocumentTextValue(currencyCode),
          direction: DocumentTextDirection.leftToRight,
        ),
      DocumentInfoItem(
        label: 'عدد السجلات',
        value: DocumentTextValue(records.length.toString()),
        direction: DocumentTextDirection.leftToRight,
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

    final nodes = <DocumentNode>[
      DocumentHeading(
        text: 'تقرير تفصيلي — ${entry.label}',
        level: 1,
        direction: DocumentTextDirection.rightToLeft,
        weight: DocumentTextWeight.bold,
      ),
      DocumentStatusBanner(
        label: 'بيانات تفصيلية مسترجعة من الخادم',
        tone: DocumentStatusTone.success,
        detail: 'تم التحقق من أحدث سجل وملخص التقرير قبل إنشاء المستند',
      ),
      DocumentInfoGrid(items: info, columns: 3, compact: true),
    ];

    if (presentation.includeMetrics && summary.metrics.isNotEmpty) {
      nodes.add(
        DocumentHeading(
          text: 'المؤشرات والإجماليات',
          level: 2,
          direction: DocumentTextDirection.rightToLeft,
        ),
      );
      nodes.add(
        DocumentMetricGrid(
          columns: 3,
          metrics: summary.metrics.map((metric) => DocumentMetric(
            label: metric.label,
            value: DocumentTextValue(
              metric.isCurrency && currencyCode != null
                  ? '${metric.value} $currencyCode'
                  : metric.value,
            ),
            caption: metric.isCurrency ? 'قيمة معتمدة من الخادم' : null,
          )),
        ),
      );
    }
    if (presentation.includeCharts) {
      nodes.addAll(_buildCharts(type, entry, summary, currencyCode));
    }

    if (records.isEmpty) {
      nodes.add(
        DocumentCallout(
          title: 'لا توجد سجلات مطابقة',
          body: 'لم يُرجع الخادم سجلات تفصيلية للمرشحات المحددة.',
          tone: DocumentStatusTone.neutral,
        ),
      );
    } else {
      nodes.add(
        DocumentHeading(
          text: 'تفاصيل السجلات',
          level: 2,
          direction: DocumentTextDirection.rightToLeft,
        ),
      );
      for (var groupIndex = 0; groupIndex < groups.length; groupIndex++) {
        final group = groups.entries.elementAt(groupIndex);
        if (presentation.groupByFieldId != null) {
          nodes.add(
            DocumentHeading(
              text:
                  '${_columnLabel(definition, entry, presentation.groupByFieldId!)}: ${group.key}',
              level: 3,
              direction: DocumentTextDirection.rightToLeft,
            ),
          );
        }
        nodes.add(
          _recordsTable(
            definition: definition,
            entry: entry,
            columns: visibleColumns,
            records: group.value,
            groupIndex: groupIndex,
          ),
        );
      }
    }

    final financialMetrics = summary.metrics
        .where((metric) => metric.isCurrency)
        .toList(growable: false);
    if (presentation.includeMetrics && financialMetrics.length > 12) {
      throw StateError(
        'عدد المؤشرات المالية يتجاوز السعة المعلنة للملخص المالي.',
      );
    }
    if (presentation.includeMetrics && financialMetrics.isNotEmpty) {
      nodes.add(
        DocumentFinancialSummary(
          title: 'ملخص القيم المالية المعتمدة',
          lines: financialMetrics.map(
                (metric) => DocumentFinancialLine(
                  label: metric.label,
                  value: DocumentTextValue(
                    '${metric.value} ${currencyCode ?? ''}'.trim(),
                  ),
                ),
              ),
        ),
      );
    }

    nodes.add(DocumentDivider());
    nodes.add(
      DocumentCallout(
        title: 'مرجع المستند',
        body:
            'RPT-${type.wireValue.toUpperCase()}-${generatedAt.millisecondsSinceEpoch} مرجع تعريفي للمستند، وليس توقيعاً رقمياً أو إثبات اعتماد إلكتروني.',
        tone: DocumentStatusTone.info,
      ),
    );
    nodes.add(
      const DocumentParagraph(
        text: 'القيم والتفاصيل من استجابة الخادم كما وردت. لم يجرِ التطبيق أي تجميع مالي أو إعادة احتساب للأرصدة أو الإجماليات.',
        direction: DocumentTextDirection.rightToLeft,
      ),
    );

    final template = OperationalReportDocumentTemplateRegistry.resolve(
      type: type,
      definition: definition,
      presentation: presentation,
      pageProfileId: pageProfileId,
    );

    final snapshot = DocumentSnapshot(
      metadata: DocumentMetadata(
        id: DocumentId(
          'netsales-operational-report-${type.wireValue}-${generatedAt.millisecondsSinceEpoch}',
        ),
        documentTypeId: DocumentTypeId('netsales.operational-report'),
        title: entry.label,
        subtitle: 'تقرير تشغيلي تفصيلي',
        reference: type.wireValue,
        locale: DocumentLocale(
          languageTag: presentation.languageTag!,
          direction: DocumentTextDirection.rightToLeft,
        ),
        createdAt: generatedAt,
      ),
      sections: [
        DocumentSection(
          id: 'operational-report',
          title: entry.label,
          nodes: nodes,
        ),
      ],
    );

    final artifact = await DocumentEnginePdfService.instance.render(
          snapshot: snapshot,
          template: template,
          options: DocumentRenderOptions(
            documentClassification: 'تقرير تشغيلي داخلي',
            generatedAt: generatedAt,
            showPageNumbers: true,
            coverPage: true,
            coverTitle: 'التقرير التشغيلي التفصيلي',
            coverSubtitle: entry.label,
            reportCategory: scopeLabel?.trim().isNotEmpty == true
                ? scopeLabel!.trim()
                : 'تقرير تفصيلي',
            reportReferenceCode: 'DTL-${type.wireValue.toUpperCase()}',
            coverMetadata: {
              'الجهة': organization,
              if (scopeLabel != null && scopeLabel.trim().isNotEmpty)
                'النطاق': scopeLabel.trim(),
              'عدد السجلات': records.length.toString(),
              'تاريخ الإصدار': _date(generatedAt),
            },
            headerText: '$organization · ${entry.label}',
            footerText:
                'NetSales — تقرير تشغيلي · ${currencyCode ?? 'بيانات غير نقدية'}',
            watermark: DocumentWatermark(
              imageBytes: logoBytes,
              opacity: 0.06,
              angleRadians: 0,
              widthFactor: 0.54,
              heightFactor: 0.42,
            ),
            branding: branding,
            maxPages: 100,
          ),
        );

    return FileExportService.instance.saveFile(
      bytes: artifact.bytes,
      fileName: 'تقرير_تفصيلي_${type.wireValue}',
      extension: 'pdf',
      folderName: 'Reports',
      namingStrategy: const FileNamingStrategy(appPrefix: 'NetSales_RPT'),
      autoOpen: true,
      showFeedback: false,
    );
  }

  List<DocumentNode> _buildCharts(
    OperationalReportType type,
    OperationalReportCatalogEntry entry,
    OperationalReportSummary summary,
    String? currencyCode,
  ) {
    final nodes = <DocumentNode>[];
    final rawCharts = summary.values['charts'];
    if (entry.chartSlots.isNotEmpty && rawCharts is! Map) {
      throw StateError('استجابة التقرير لا تحتوي على بيانات الرسوم المعلنة.');
    }

    for (final slot in entry.chartSlots) {
      if (rawCharts is! Map || !rawCharts.containsKey(slot.id)) {
        throw StateError('بيانات الرسم ${slot.id} غير موجودة في استجابة الخادم.');
      }
      final rawSlotPoints = rawCharts[slot.id];
      if (rawSlotPoints is! List) {
        throw StateError('صيغة بيانات الرسم ${slot.id} غير صالحة.');
      }
      if (rawSlotPoints.isEmpty) continue;
      if (slot.valueKey == 'amount' && currencyCode == null) {
        throw StateError(
          'رمز العملة مفقود للرسم المالي ${slot.id}؛ لم يتم إسقاط الرسم.',
        );
      }

      final chartType = switch (slot.chartType) {
        'bar' => DocumentChartType.bar,
        'line' => DocumentChartType.line,
        'pie' => DocumentChartType.pie,
        'donut' => DocumentChartType.donut,
        _ => throw UnsupportedError(
            'نوع الرسم غير مدعوم دون تحويل: ${slot.chartType}',
          ),
      };

      final points = <DocumentChartPoint>[];
      for (var index = 0; index < rawSlotPoints.length; index++) {
        final rawItem = rawSlotPoints[index];
        if (rawItem is! Map) {
          throw StateError('نقطة الرسم ${slot.id} رقم ${index + 1} غير صالحة.');
        }
        final raw = Map<String, dynamic>.from(rawItem);
        final rawValue = raw[slot.valueKey];
        final value = rawValue is num
            ? rawValue.toDouble()
            : double.tryParse(rawValue?.toString() ?? '');
        if (value == null || !value.isFinite) {
          throw StateError(
            'قيمة الرسم ${slot.id} رقم ${index + 1} لا يمكن تمثيلها بدقة.',
          );
        }
        final rawLabel = raw[slot.labelKey]?.toString().trim() ?? '';
        if (rawLabel.isEmpty) {
          throw StateError(
            'تسمية نقطة الرسم ${slot.id} رقم ${index + 1} مفقودة.',
          );
        }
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

      final maxPoints =
          chartType == DocumentChartType.pie ||
              chartType == DocumentChartType.donut
          ? 12
          : 24;
      if (points.length > maxPoints) {
        throw StateError(
          'الرسم ${slot.id} يتجاوز عدد النقاط المدعوم لهذا النوع.',
        );
      }
      if ((chartType == DocumentChartType.pie ||
              chartType == DocumentChartType.donut) &&
          (points.any((point) => point.value < 0) ||
              points.every((point) => point.value == 0))) {
        throw StateError(
          'قيم الرسم الدائري ${slot.id} غير صالحة للتمثيل.',
        );
      }

      final chartTitle = slot.valueKey == 'amount'
          ? '${slot.label} ($currencyCode)'
          : slot.label;
      nodes.add(
        DocumentChart(
          title: chartTitle,
          type: chartType,
          series: [
            DocumentChartSeries(
              id: slot.id,
              label: chartTitle,
              points: points,
            ),
          ],
        ),
      );
    }
    return nodes;
  }

  DocumentTable _recordsTable({
    required ReportDefinition definition,
    required OperationalReportCatalogEntry entry,
    required List<ReportColumnDefinition> columns,
    required List<OperationalReportRecord> records,
    required int groupIndex,
  }) {
    final tableColumns = columns
        .map(
          (column) => DocumentTableColumn(
            id: column.id,
            label: _columnLabel(definition, entry, column.id),
            alignment: _alignment(column.dataType),
          ),
        )
        .toList(growable: false);
    final rows = records
        .asMap()
        .entries
        .map((entryRow) {
          return DocumentTableRow(
            id: 'group-$groupIndex-row-${entryRow.key}',
            cells: columns
                .map(
                  (column) => DocumentTableCell(
                    value: DocumentTextValue(
                      _cellValue(entryRow.value, column),
                    ),
                    direction: _direction(column.dataType),
                  ),
                )
                .toList(growable: false),
          );
        })
        .toList(growable: false);
    final weights = columns
        .map((column) => column.dataType == ReportDataType.text ? 2.0 : 1.0)
        .toList(growable: false);
    return DocumentTable(
      columns: tableColumns,
      rows: rows,
      style: DocumentTableStyle(columnWeights: weights),
    );
  }

  List<OperationalReportRecord> _sortRecords(
    List<OperationalReportRecord> records,
    List<ReportSortOption> sorts,
  ) {
    if (sorts.isEmpty) return List<OperationalReportRecord>.of(records);
    final indexed = records.asMap().entries.toList(growable: false);
    indexed.sort((left, right) {
      for (final sort in sorts) {
        final leftValue = left.value.valueAt(sort.fieldId);
        final rightValue = right.value.valueAt(sort.fieldId);
        final comparison = _compareValues(leftValue, rightValue);
        if (comparison != 0) {
          if (leftValue == null || rightValue == null) return comparison;
          return sort.direction == ReportSortDirection.ascending
              ? comparison
              : -comparison;
        }
      }
      return left.key.compareTo(right.key);
    });
    return indexed.map((entry) => entry.value).toList(growable: false);
  }

  int _compareValues(dynamic left, dynamic right) {
    if (left == null && right == null) return 0;
    if (left == null) return 1;
    if (right == null) return -1;
    final leftNumber = left is num ? left : num.tryParse(left.toString());
    final rightNumber = right is num ? right : num.tryParse(right.toString());
    if (leftNumber != null && rightNumber != null) {
      return leftNumber.compareTo(rightNumber);
    }
    final leftDate = DateTime.tryParse(left.toString());
    final rightDate = DateTime.tryParse(right.toString());
    if (leftDate != null && rightDate != null) {
      return leftDate.compareTo(rightDate);
    }
    if (left is bool && right is bool) {
      return (left ? 1 : 0).compareTo(right ? 1 : 0);
    }
    return left.toString().toLowerCase().compareTo(
      right.toString().toLowerCase(),
    );
  }

  Map<String, List<OperationalReportRecord>> _groupRecords(
    List<OperationalReportRecord> records,
    String? groupByFieldId,
  ) {
    if (groupByFieldId == null) return {'': records};
    final groups = <String, List<OperationalReportRecord>>{};
    for (final record in records) {
      final value = record.textAt(groupByFieldId, fallback: 'غير محدد');
      groups.putIfAbsent(value, () => <OperationalReportRecord>[]).add(record);
    }
    return groups;
  }

  String _cellValue(
    OperationalReportRecord record,
    ReportColumnDefinition column,
  ) {
    final value = record.valueAt(column.id);
    if (value == null) return '—';
    if (value is bool) return value ? 'نعم' : 'لا';
    if (value is DateTime) return value.toIso8601String();
    if (value is Map || value is List) return '—';
    final text = value.toString().trim();
    return text.isEmpty ? '—' : text;
  }

  String _columnLabel(
    ReportDefinition definition,
    OperationalReportCatalogEntry entry,
    String id,
  ) => entry.columnLabels[id] ?? definition.column(id)?.labelKey ?? id;

  DocumentCellAlignment _alignment(ReportDataType type) => switch (type) {
    ReportDataType.integer ||
    ReportDataType.decimal => DocumentCellAlignment.decimal,
    _ => DocumentCellAlignment.leading,
  };

  DocumentTextDirection _direction(ReportDataType type) => switch (type) {
    ReportDataType.integer ||
    ReportDataType.decimal ||
    ReportDataType.date ||
    ReportDataType.dateTime => DocumentTextDirection.leftToRight,
    _ => DocumentTextDirection.rightToLeft,
  };

  String? _currencyCode(OperationalReportSummary summary) {
    final hasCurrencyMetrics = summary.metrics.any(
      (metric) => metric.isCurrency,
    );
    final raw = summary.values['currency_code'];
    if (raw == null && !hasCurrencyMetrics) return null;
    if (raw is! String || !RegExp(r'^[A-Z]{3}$').hasMatch(raw.trim())) {
      throw StateError('رمز العملة غير موجود أو غير صالح في ملخص التقرير.');
    }
    return raw.trim();
  }

  String _date(DateTime value) =>
      value.toIso8601String().replaceFirst('T', ' ').substring(0, 19);

}
