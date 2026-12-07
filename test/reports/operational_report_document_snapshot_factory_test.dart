import 'package:document_engine/document_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/features/reports/data/factories/operational_report_document_snapshot_factory.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_catalog.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_filter_display.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_summary.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';

void main() {
  final generatedAt = DateTime.utc(2026, 12, 6, 10, 30);

  ReportPresentationOptions presentation({
    String? languageTag = 'ar-YE',
    bool includeMetrics = true,
    bool includeCharts = false,
  }) => ReportPresentationOptions(
    languageTag: languageTag,
    includeMetrics: includeMetrics,
    includeCharts: includeCharts,
  );

  DocumentSnapshot buildSnapshot({
    required OperationalReportSummary summary,
    ReportPresentationOptions? options,
    List<OperationalReportFilterDisplay> filters = const [],
  }) => OperationalReportDocumentSnapshotFactory.build(
    type: OperationalReportType.sales,
    summary: summary,
    organizationName: 'شركة الشبكة',
    generatedAt: generatedAt,
    activeFilters: filters,
    scopeLabel: 'الشبكة بالكامل',
    presentation: options ?? presentation(),
  );

  List<DocumentNode> allNodes(DocumentSnapshot snapshot) =>
      snapshot.sections.expand((section) => section.nodes).toList();

  test('preserves server financial values without client arithmetic', () {
    final summary = OperationalReportSummary(
      {
        'currency_code': 'YER',
        'gross_sales': '12345678901234567890.123400',
        'paid_amount': '500.00',
      },
      metricDefinitions: [
        ReportMetricSlotDefinition(
          id: 'gross_sales',
          labelKey: 'gross_sales',
          dataType: ReportDataType.decimal,
        ),
        ReportMetricSlotDefinition(
          id: 'paid_amount',
          labelKey: 'paid_amount',
          dataType: ReportDataType.decimal,
        ),
      ],
      metricLabels: const {
        'gross_sales': 'إجمالي المبيعات',
        'paid_amount': 'المبالغ المحصلة',
      },
      reportTitle: 'تقرير المبيعات',
    );

    final snapshot = buildSnapshot(
      summary: summary,
      filters: const [
        OperationalReportFilterDisplay(
          id: 'status',
          label: 'الحالة',
          value: 'مسدد',
        ),
      ],
    );

    expect(snapshot.metadata.locale.languageTag, 'ar-YE');
    expect(
      snapshot.metadata.locale.direction,
      DocumentTextDirection.rightToLeft,
    );
    expect(snapshot.metadata.title, 'ملخص تقرير المبيعات');

    final nodes = allNodes(snapshot);
    final metricGrid = nodes.whereType<DocumentMetricGrid>().single;
    expect(metricGrid.metrics, hasLength(2));
    expect(
      (metricGrid.metrics.first.value as DocumentTextValue).value,
      '12345678901234567890.123400 YER',
    );

    final financial = nodes.whereType<DocumentFinancialSummary>().single;
    expect(financial.lines, hasLength(2));
    expect(
      (financial.lines.first.value as DocumentTextValue).value,
      '12345678901234567890.123400 YER',
    );

    final infoGrid = nodes.whereType<DocumentInfoGrid>().single;
    expect(
      infoGrid.items.any(
        (item) =>
            item.label == 'الحالة' &&
            item.value is DocumentTextValue &&
            (item.value as DocumentTextValue).value == 'مسدد',
      ),
      isTrue,
    );
  });

  test(
    'omits metrics only when the explicit presentation choice excludes them',
    () {
      final summary = OperationalReportSummary(
        {'orders_count': 17, 'gross_sales': '1700.00', 'currency_code': 'YER'},
        metricDefinitions: [
          ReportMetricSlotDefinition(
            id: 'orders_count',
            labelKey: 'orders_count',
            dataType: ReportDataType.integer,
          ),
          ReportMetricSlotDefinition(
            id: 'gross_sales',
            labelKey: 'gross_sales',
            dataType: ReportDataType.decimal,
          ),
        ],
      );

      final snapshot = buildSnapshot(
        summary: summary,
        options: presentation(includeMetrics: false),
      );

      expect(allNodes(snapshot).whereType<DocumentMetricGrid>(), isEmpty);
      expect(allNodes(snapshot).whereType<DocumentFinancialSummary>(), isEmpty);
    },
  );

  test(
    'preserves the server-declared chart type, labels and source display value',
    () {
      final summary = OperationalReportSummary(
        {
          'currency_code': 'YER',
          'charts': {
            'daily_sales': [
              {'period': '2026-12-01', 'amount': '1250.5000'},
              {'period': '2026-12-02', 'amount': '975.2500'},
            ],
          },
        },
        chartSlots: const [
          OperationalReportChartSlot(
            id: 'daily_sales',
            label: 'المبيعات اليومية',
            chartType: 'line',
            valueKey: 'amount',
            labelKey: 'period',
          ),
        ],
      );

      final snapshot = buildSnapshot(
        summary: summary,
        options: presentation(includeCharts: true, includeMetrics: false),
      );

      final chart = allNodes(snapshot).whereType<DocumentChart>().single;
      expect(chart.type, DocumentChartType.line);
      expect(chart.series.single.points, hasLength(2));
      expect(chart.series.single.points.first.displayValue, '1250.5000');
      expect(chart.series.single.points.first.label, isNotEmpty);
    },
  );

  test('rejects missing currency for financial metrics and charts', () {
    final metricSummary = OperationalReportSummary(
      {'gross_sales': '100.00'},
      metricDefinitions: [
        ReportMetricSlotDefinition(
          id: 'gross_sales',
          labelKey: 'gross_sales',
          dataType: ReportDataType.decimal,
        ),
      ],
    );
    expect(() => buildSnapshot(summary: metricSummary), throwsStateError);

    final chartSummary = OperationalReportSummary(
      {
        'charts': {
          'daily_sales': [
            {'period': '2026-12-01', 'amount': '100.00'},
          ],
        },
      },
      chartSlots: const [
        OperationalReportChartSlot(
          id: 'daily_sales',
          label: 'المبيعات اليومية',
          chartType: 'line',
          valueKey: 'amount',
          labelKey: 'period',
        ),
      ],
    );
    expect(
      () => buildSnapshot(
        summary: chartSummary,
        options: presentation(includeCharts: true, includeMetrics: false),
      ),
      throwsStateError,
    );
  });

  test(
    'rejects unsupported chart types instead of substituting a different chart',
    () {
      final summary = OperationalReportSummary(
        {
          'currency_code': 'YER',
          'charts': {
            'unsupported': [
              {'period': '2026-12-01', 'amount': 10},
            ],
          },
        },
        chartSlots: const [
          OperationalReportChartSlot(
            id: 'unsupported',
            label: 'Unsupported chart',
            chartType: 'radar',
            valueKey: 'amount',
            labelKey: 'period',
          ),
        ],
      );

      expect(
        () => buildSnapshot(
          summary: summary,
          options: presentation(includeCharts: true, includeMetrics: false),
        ),
        throwsUnsupportedError,
      );
    },
  );

  test('uses an explicit report title fallback and stable date formatting', () {
    expect(
      OperationalReportDocumentSnapshotFactory.reportTitle(
        const OperationalReportSummary({}),
        OperationalReportType.sales,
      ),
      'sales',
    );
    expect(
      OperationalReportDocumentSnapshotFactory.formatDate(generatedAt),
      '2026-12-06 10:30:00',
    );
  });

  test(
    'requires an explicit document language before building the snapshot',
    () {
      expect(
        () => buildSnapshot(
          summary: const OperationalReportSummary({}),
          options: presentation(languageTag: null, includeMetrics: false),
        ),
        throwsStateError,
      );
    },
  );
}
