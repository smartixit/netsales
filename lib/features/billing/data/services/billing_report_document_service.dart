import 'dart:typed_data';

import 'package:document_engine/document_engine.dart';
import 'package:netsales/core/services/document_engine_pdf_service.dart';
import 'package:netsales/core/services/file_export_service.dart';
import 'package:netsales/core/themes/netsales_document_theme.dart';
import 'package:netsales/features/billing/domain/entities/billing_report_export_result.dart';
import 'package:netsales/features/billing/domain/services/billing_report_document_exporter.dart';

/// Branded Arabic executive PDF summaries for Billing reports.
/// Financial totals are consumed from the API response and never recalculated here.
class BillingReportDocumentService
    implements BillingReportDocumentExporter {
  BillingReportDocumentService._();
  static final BillingReportDocumentService instance =
      BillingReportDocumentService._();

  @override
  Future<BillingReportExportResult> saveCsv({
    required Uint8List bytes,
    required String reportType,
  }) async {
    final result = await FileExportService.instance.saveFile(
      bytes: bytes,
      fileName: 'Billing-$reportType',
      extension: 'csv',
      namingStrategy: FileNamingStrategy.report,
      autoOpen: false,
    );
    return BillingReportExportResult(
      isSuccess: result.isSuccess,
      errorMessage: result.errorMessage,
    );
  }

  @override
  Future<BillingReportExportResult> exportSummary({
    required String reportType,
    required String reportLabel,
    required Map<String, dynamic> summary,
    required bool includeMetrics,
    required bool includeCharts,
    required List<Map<String, dynamic>> charts,
    required List<Map<String, dynamic>> rows,
    required List<Map<String, dynamic>> columns,
    required String localeTag,
    required String? fromDate,
    required String? toDate,
    required String? status,
    required String? search,
    required bool Function() isCurrent,
  }) async {
    final generatedAt = DateTime.now();
    final isArabic = localeTag.toLowerCase().startsWith('ar');
    final branding = await DocumentEnginePdfService.instance.loadBranding(
      organizationName: 'NetSales',
      tagline: isArabic
          ? 'تقارير الاشتراكات والفوترة'
          : 'Subscription and Billing Reports',
    );
    final logo = branding.logoBytes ?? branding.appLogoBytes;
    if (rows.length > 1500) {
      throw StateError(
        'يتجاوز التقرير الحد الآمن لملف PDF؛ استخدم تصدير CSV الكامل.',
      );
    }
    final metricRows = <DocumentTableRow>[];
    void addValue(String label, dynamic value) {
      if (value is Map<String, dynamic>) {
        for (final entry in value.entries) {
          addValue('$label / ${entry.key.replaceAll('_', ' ')}', entry.value);
        }
      } else if (value is List<dynamic>) {
        for (var index = 0; index < value.length; index++) {
          addValue('$label ${index + 1}', value[index]);
        }
      } else {
        if (metricRows.length >= 300) {
          throw StateError('يتجاوز ملخص التقرير الحد الآمن لعناصر PDF.');
        }
        metricRows.add(
          DocumentTableRow(
            id: 'billing-summary-${metricRows.length + 1}',
            cells: [
              DocumentTableCell(
                value: DocumentTextValue(label),
                direction: isArabic
                    ? DocumentTextDirection.rightToLeft
                    : DocumentTextDirection.leftToRight,
              ),
              DocumentTableCell(
                value: _documentValue(value, localeTag),
                direction: _valueDirection(value, isArabic),
              ),
            ],
          ),
        );
      }
    }

    for (final entry in summary.entries) {
      addValue(_label(entry.key, localeTag), entry.value);
    }
    if (metricRows.isEmpty) {
      metricRows.add(
        DocumentTableRow(
          id: 'billing-summary-empty',
          cells: [
            DocumentTableCell(
              value: DocumentTextValue(isArabic ? 'النتيجة' : 'Result'),
              direction: isArabic
                  ? DocumentTextDirection.rightToLeft
                  : DocumentTextDirection.leftToRight,
            ),
            DocumentTableCell(
              value: DocumentTextValue(
                isArabic ? 'لا توجد مؤشرات متاحة' : 'No metrics available',
              ),
            ),
          ],
        ),
      );
    }
    final statusInfo = status != null && status.isNotEmpty
        ? DocumentInfoItem(
            label: isArabic ? 'الحالة' : 'Status',
            value: DocumentTextValue(status),
            direction: DocumentTextDirection.leftToRight,
          )
        : null;
    final searchInfo = search != null && search.isNotEmpty
        ? DocumentInfoItem(
            label: isArabic ? 'بحث' : 'Search',
            value: DocumentTextValue(search),
            direction: isArabic
                ? DocumentTextDirection.rightToLeft
                : DocumentTextDirection.leftToRight,
          )
        : null;
    final info = <DocumentInfoItem>[
      DocumentInfoItem(
        label: isArabic ? 'التقرير' : 'Report',
        value: DocumentTextValue(reportLabel),
        direction: isArabic
            ? DocumentTextDirection.rightToLeft
            : DocumentTextDirection.leftToRight,
      ),
      DocumentInfoItem(
        label: isArabic ? 'النطاق' : 'Scope',
        value: DocumentTextValue(
          isArabic ? 'حساب فوترة الشبكة' : 'Network billing account',
        ),
        direction: isArabic
            ? DocumentTextDirection.rightToLeft
            : DocumentTextDirection.leftToRight,
      ),
      DocumentInfoItem(
        label: isArabic ? 'تاريخ الإنشاء' : 'Generated at',
        value: DocumentTextValue(_date(generatedAt)),
        direction: DocumentTextDirection.leftToRight,
      ),
      if (fromDate != null)
        DocumentInfoItem(
          label: isArabic ? 'من تاريخ' : 'From date',
          value: DocumentTextValue(fromDate),
          direction: DocumentTextDirection.leftToRight,
        ),
      if (toDate != null)
        DocumentInfoItem(
          label: isArabic ? 'إلى تاريخ' : 'To date',
          value: DocumentTextValue(toDate),
          direction: DocumentTextDirection.leftToRight,
        ),
      ?statusInfo,
      ?searchInfo,
    ];
    final snapshot = DocumentSnapshot(
      metadata: DocumentMetadata(
        id: DocumentId(
          'billing-report-$reportType-${generatedAt.microsecondsSinceEpoch}',
        ),
        documentTypeId: DocumentTypeId('netsales.billing-report'),
        title: reportLabel,
        subtitle: isArabic
            ? 'ملخص تنفيذي لتقارير الاشتراكات والفوترة'
            : 'Executive subscription and billing report',
        locale: DocumentLocale(
          languageTag: localeTag,
          direction: isArabic
              ? DocumentTextDirection.rightToLeft
              : DocumentTextDirection.leftToRight,
        ),
        createdAt: generatedAt,
        timeZoneId: 'Asia/Aden',
      ),
      sections: [
        DocumentSection(
          id: 'billing-report-summary',
          nodes: [
            DocumentHeading(
              text: reportLabel,
              level: 1,
              direction: isArabic
                  ? DocumentTextDirection.rightToLeft
                  : DocumentTextDirection.leftToRight,
              weight: DocumentTextWeight.bold,
            ),
            DocumentStatusBanner(
              label: isArabic
                  ? 'ملخص محسوب على الخادم'
                  : 'Server-calculated summary',
              tone: DocumentStatusTone.success,
              detail: isArabic
                  ? 'لم يُجرِ التطبيق أي إعادة احتساب للمؤشرات المالية أو الأرصدة.'
                  : 'The client does not recalculate financial totals or balances.',
            ),
            DocumentInfoGrid(items: info, columns: 3, compact: true),
            if (includeMetrics) ...[
              DocumentHeading(
                text: isArabic ? 'المؤشرات والنتائج' : 'Summary metrics',
                level: 2,
                direction: isArabic
                    ? DocumentTextDirection.rightToLeft
                    : DocumentTextDirection.leftToRight,
              ),
              ..._metricGrids(metricRows),
            ],
            if (includeCharts) ..._buildCharts(charts, isArabic),
            if (rows.isNotEmpty) ...[
              DocumentHeading(
                text: isArabic ? 'تفاصيل السجلات' : 'Detailed records',
                level: 2,
                direction: isArabic
                    ? DocumentTextDirection.rightToLeft
                    : DocumentTextDirection.leftToRight,
              ),
              DocumentTable(
                columns: columns
                    .take(10)
                    .map(
                      (column) => DocumentTableColumn(
                        id: (column['id'] ?? column['key'] ?? 'column')
                            .toString()
                            .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_'),
                        label: _label(
                          (column['id'] ??
                                  column['key'] ??
                                  column['label'] ??
                                  '')
                              .toString(),
                          localeTag,
                        ),
                      ),
                    )
                    .toList(),
                rows: rows
                    .asMap()
                    .entries
                    .map(
                      (entry) => DocumentTableRow(
                        id: 'billing-detail-${entry.key}',
                        cells: columns.take(10).map((column) {
                          final key = (column['key'] ?? column['id'] ?? '')
                              .toString();
                          return DocumentTableCell(
                            value: _documentValue(entry.value[key], localeTag),
                            direction: _valueDirection(
                              entry.value[key],
                              isArabic,
                            ),
                          );
                        }).toList(),
                      ),
                    )
                    .toList(),
                style: DocumentTableStyle(stripedRows: true, compact: true),
              ),
            ],
            DocumentParagraph(
              text: isArabic
                  ? 'المبالغ محفوظة كما وردت من الخادم وبوحداتها الأصلية. لا تجمع القيم بين عملات مختلفة.'
                  : 'Amounts are presented in their original minor units. Values across currencies are never combined.',
              direction: isArabic
                  ? DocumentTextDirection.rightToLeft
                  : DocumentTextDirection.leftToRight,
            ),
          ],
        ),
      ],
    );
    final template = DocumentTemplateDefinition(
      id: TemplateId('netsales.billing-report.$reportType.executive'),
      version: TemplateVersion(major: 1, minor: 0, patch: 0),
      documentTypeId: DocumentTypeId('netsales.billing-report'),
      displayName: 'NetSales $reportLabel Executive',
      supportedLocaleTags: [localeTag, 'ar-YE', 'en'],
      capabilities: TemplateCapabilities([
        TemplateCapability.coverPage,
        TemplateCapability.repeatingHeader,
        TemplateCapability.repeatingFooter,
        TemplateCapability.pageNumbering,
        TemplateCapability.tables,
        TemplateCapability.metrics,
        TemplateCapability.watermark,
        TemplateCapability.portraitPage,
      ]),
      theme: NetSalesDocumentThemes.executiveEditorial,
      pageProfile: DocumentPageProfile.a4Portrait(
        marginTop: 38,
        marginRight: 36,
        marginBottom: 42,
        marginLeft: 36,
      ),
      layout: DocumentTemplateLayout.executive,
    );
    final artifact = await DocumentEnginePdfService.instance.render(
      snapshot: snapshot,
      template: template,
      options: DocumentRenderOptions(
        generatedAt: generatedAt,
        showPageNumbers: true,
        documentClassification: isArabic
            ? 'تقرير فوترة داخلي'
            : 'Internal billing report',
        coverPage: true,
        coverTitle: isArabic
            ? 'تقرير الفوترة التنفيذي'
            : 'Executive Billing Report',
        coverSubtitle: reportLabel,
        coverMetadata: {
          (isArabic ? 'الجهة' : 'Organization'): 'NetSales',
          (isArabic ? 'تاريخ الإصدار' : 'Generated at'): _date(generatedAt),
          (isArabic ? 'من تاريخ' : 'From'): ?fromDate,
          (isArabic ? 'إلى تاريخ' : 'To'): ?toDate,
        },
        headerText: 'NetSales · $reportLabel',
        footerText: isArabic
            ? 'تقرير فوترة — بيانات معتمدة من الخادم'
            : 'Billing report — server-authoritative data',
        watermark: logo == null
            ? null
            : DocumentWatermark(
                imageBytes: logo,
                opacity: 0.075,
                angleRadians: -0.6108652381980153,
                widthFactor: 0.58,
                heightFactor: 0.46,
              ),
        branding: branding,
        maxPages: 100,
      ),
    );
    if (!isCurrent()) {
      throw StateError(
        'تغير نطاق التقرير أثناء تجهيز PDF؛ لم يتم حفظ المستند القديم.',
      );
    }
    final result = await FileExportService.instance.saveFile(
      bytes: artifact.bytes,
      fileName: 'Billing-$reportType-Summary',
      extension: 'pdf',
      folderName: 'Reports',
      namingStrategy: FileNamingStrategy.report,
      autoOpen: true,
      showFeedback: false,
    );
    return BillingReportExportResult(
      isSuccess: result.isSuccess,
      errorMessage: result.errorMessage,
    );
  }

  List<DocumentNode> _buildCharts(
    List<Map<String, dynamic>> charts,
    bool isArabic,
  ) {
    final nodes = <DocumentNode>[];
    var omitted = 0;

    if (charts.length > 8) {
      omitted += charts.length - 8;
    }

    for (final chart in charts.take(8)) {
      final id = chart['id']?.toString().trim() ?? '';
      final title = chart['title']?.toString().trim() ?? '';
      final rawData = chart['data'];
      final data = rawData is List
          ? rawData.whereType<Map<String, dynamic>>().toList(growable: false)
          : const <Map<String, dynamic>>[];
      final rawType = chart['type']?.toString().toLowerCase();
      final type = switch (rawType) {
        'line' => DocumentChartType.line,
        'pie' => DocumentChartType.pie,
        'donut' => DocumentChartType.donut,
        _ => DocumentChartType.bar,
      };
      final maxPoints =
          type == DocumentChartType.pie || type == DocumentChartType.donut
          ? 12
          : 24;

      final rawSeries = chart['series'];
      final seriesDefinitions = rawSeries is List
          ? rawSeries.whereType<Map<String, dynamic>>().toList(growable: false)
          : const <Map<String, dynamic>>[];
      final definitions =
          seriesDefinitions.isEmpty &&
              (type == DocumentChartType.pie || type == DocumentChartType.donut)
          ? const <Map<String, dynamic>>[
              {'key': 'value', 'label': 'القيمة'},
            ]
          : seriesDefinitions;

      if (id.isEmpty ||
          title.isEmpty ||
          data.isEmpty ||
          data.length > maxPoints ||
          definitions.isEmpty ||
          definitions.length > 4) {
        omitted++;
        continue;
      }

      final renderedSeries = <DocumentChartSeries>[];
      var invalidSeries = false;
      for (final definition in definitions) {
        final key = definition['key']?.toString() ?? '';
        final label = definition['label']?.toString().trim() ?? '';
        if (key.isEmpty || label.isEmpty) {
          invalidSeries = true;
          break;
        }

        final points = <DocumentChartPoint>[];
        for (final item in data) {
          final rawValue = item[key];
          final value = rawValue is num
              ? rawValue.toDouble()
              : double.tryParse(rawValue?.toString() ?? '');
          final pointLabel = item['label']?.toString().trim() ?? '';
          if (value == null || !value.isFinite || pointLabel.isEmpty) {
            continue;
          }
          points.add(
            DocumentChartPoint(
              label: pointLabel,
              value: value,
              displayValue: rawValue.toString(),
            ),
          );
        }

        if (points.isEmpty ||
            ((type == DocumentChartType.pie ||
                    type == DocumentChartType.donut) &&
                (points.any((point) => point.value < 0) ||
                    points.every((point) => point.value == 0)))) {
          invalidSeries = true;
          break;
        }

        renderedSeries.add(
          DocumentChartSeries(id: '$id-$key', label: label, points: points),
        );
      }

      if (invalidSeries || renderedSeries.isEmpty) {
        omitted++;
        continue;
      }

      nodes.add(
        DocumentChart(title: title, type: type, series: renderedSeries),
      );
    }

    if (nodes.isNotEmpty) {
      nodes.insert(
        0,
        DocumentHeading(
          text: isArabic ? 'الرسوم البيانية' : 'Charts',
          level: 2,
          direction: isArabic
              ? DocumentTextDirection.rightToLeft
              : DocumentTextDirection.leftToRight,
        ),
      );
    }

    if (omitted > 0) {
      nodes.add(
        DocumentCallout(
          title: isArabic ? 'بعض الرسوم لم تُدرج' : 'Some charts were omitted',
          body: isArabic
              ? 'تجاوزت بعض الرسوم حدود النقاط أو احتوت قيماً لا يدعمها نوع الرسم. بقيت البيانات التفصيلية دون حذف.'
              : 'Some charts exceeded rendering limits or contained unsupported values. Detail rows were preserved.',
          tone: DocumentStatusTone.warning,
        ),
      );
    }

    return nodes;
  }

  List<DocumentNode> _metricGrids(List<DocumentTableRow> rows) {
    const metricsPerGrid = 12;
    return [
      for (var start = 0; start < rows.length; start += metricsPerGrid)
        DocumentMetricGrid(
          columns: 3,
          metrics: rows
              .skip(start)
              .take(metricsPerGrid)
              .map(
                (row) => DocumentMetric(
                  label: (row.cells[0].value as DocumentTextValue).value,
                  value: row.cells[1].value,
                ),
              ),
        ),
    ];
  }

  String _label(String key, String localeTag) {
    if (!localeTag.toLowerCase().startsWith('ar')) return _englishLabel(key);
    const labels = <String, String>{
      'record_count': 'عدد السجلات',
      'active_subscriptions': 'الاشتراكات النشطة',
      'trialing_subscriptions': 'الاشتراكات التجريبية',
      'past_due_subscriptions': 'اشتراكات متأخرة السداد',
      'canceled_subscriptions': 'الاشتراكات الملغاة',
      'status_distribution': 'توزيع الحالات',
      'subscriptions_by_currency': 'الاشتراكات حسب العملة',
      'trial_eligible': 'التجارب المؤهلة',
      'trial_reserved': 'التجارب المحجوزة',
      'pending_approval': 'بانتظار الموافقة',
      'trial_started': 'التجارب التي بدأت',
      'trial_completed': 'التجارب المكتملة',
      'conversion_invoice_issued': 'فواتير التحويل الصادرة',
      'paid_conversion': 'التحويلات المدفوعة',
      'expired_without_conversion': 'تجارب منتهية دون تحويل',
      'rejected': 'مرفوضة',
      'revoked': 'مسحوبة',
      'eligible_to_reserved_percent': 'نسبة الأهلية إلى الحجز',
      'reserved_to_started_percent': 'نسبة الحجز إلى البدء',
      'started_to_completed_percent': 'نسبة البدء إلى الإكمال',
      'completed_to_invoice_percent': 'نسبة الإكمال إلى إصدار الفاتورة',
      'invoice_to_paid_percent': 'نسبة الفاتورة إلى التحصيل',
      'trial_conversion_percent': 'معدل تحويل التجربة',
      'average_reservation_to_approval_hours':
          'متوسط الانتظار حتى الموافقة (ساعة)',
      'average_approval_to_start_hours':
          'متوسط الانتظار من الموافقة إلى البدء (ساعة)',
      'mrr_minor': 'الإيراد الشهري المتكرر (وحدة صغرى)',
      'arr_minor': 'الإيراد السنوي المتكرر (وحدة صغرى)',
      'invoiced_minor': 'إجمالي الفواتير (وحدة صغرى)',
      'credited_minor': 'الإشعارات الدائنة (وحدة صغرى)',
      'outstanding_minor': 'الرصيد المستحق (وحدة صغرى)',
      'gross_collected_minor': 'إجمالي التحصيل (وحدة صغرى)',
      'refunded_minor': 'المبالغ المستردة (وحدة صغرى)',
      'net_collected_minor': 'صافي التحصيل (وحدة صغرى)',
      'recognized_in_period_minor':
          'الإيراد المعترف به خلال الفترة (وحدة صغرى)',
      'recognized_to_date_minor': 'الإيراد المعترف به حتى تاريخه (وحدة صغرى)',
      'deferred_revenue_minor': 'الإيراد المؤجل (وحدة صغرى)',
      'current_minor': 'غير متأخر (وحدة صغرى)',
      'days_1_30_minor': 'متأخر 1–30 يوماً (وحدة صغرى)',
      'days_31_60_minor': 'متأخر 31–60 يوماً (وحدة صغرى)',
      'days_61_90_minor': 'متأخر 61–90 يوماً (وحدة صغرى)',
      'over_90_minor': 'متأخر أكثر من 90 يوماً (وحدة صغرى)',
      'currency_code': 'رمز العملة',
      'currency_name': 'اسم العملة',
      'decimal_places': 'المنازل العشرية',
      'currency_id': 'معرّف العملة',
      'invoice_count': 'عدد الفواتير',
      'status': 'الحالة',
      'event_type': 'نوع الحدث',
      'plan_name': 'الخطة',
      'plan_key': 'رمز الخطة',
      'trial_redemption_id': 'معرّف استرداد التجربة',
      'billing_subscription_id': 'معرّف الاشتراك',
      'invoice_number': 'رقم الفاتورة',
      'payment_reference': 'مرجع الدفع',
      'refund_reference': 'مرجع الاسترداد',
      'amount_minor': 'المبلغ (وحدة صغرى)',
      'quantity': 'الكمية',
      'period_start': 'بداية الفترة',
      'period_end': 'نهاية الفترة',
      'current_period_start': 'بداية فترة الاشتراك',
      'current_period_end': 'نهاية فترة الاشتراك',
      'reserved_at': 'وقت الحجز',
      'started_at': 'وقت البدء',
      'completed_at': 'وقت الإكمال',
      'due_on': 'تاريخ الاستحقاق',
      'issued_on': 'تاريخ الإصدار',
      'created_at': 'تاريخ الإنشاء',
      'occurred_at': 'وقت الحدث',
      'name': 'الاسم',
      'email': 'البريد الإلكتروني',
    };
    return labels[key] ?? key.replaceAll('_', ' ');
  }

  DocumentValue _documentValue(dynamic value, String localeTag) {
    if (value is int) return DocumentIntegerValue(value);
    if (value is double && value.isFinite) {
      return DocumentTextValue(value.toString());
    }
    if (value is bool) {
      return DocumentTextValue(
        localeTag.toLowerCase().startsWith('ar')
            ? (value ? 'نعم' : 'لا')
            : (value ? 'Yes' : 'No'),
      );
    }
    if (value is String) {
      final isArabic = localeTag.toLowerCase().startsWith('ar');
      final statuses = <String, String>{
        'ACTIVE': 'نشط',
        'TRIALING': 'تجريبي',
        'INCOMPLETE': 'غير مكتمل',
        'PAST_DUE': 'متأخر السداد',
        'PAUSED': 'متوقف مؤقتاً',
        'SUSPENDED': 'معلق',
        'CANCELED': 'ملغي',
        'EXPIRED': 'منتهي',
        'PAID': 'مدفوعة',
        'OPEN': 'مفتوحة',
        'PARTIALLY_PAID': 'مدفوعة جزئياً',
        'VOID': 'ملغاة',
        'VERIFIED': 'معتمدة',
        'PENDING_REVIEW': 'بانتظار المراجعة',
        'FAILED': 'فاشلة',
        'REJECTED': 'مرفوضة',
        'REFUNDED': 'مستردة',
        'PARTIALLY_REFUNDED': 'مستردة جزئياً',
        'COMPLETED': 'مكتملة',
        'PENDING_APPROVAL': 'بانتظار الموافقة',
        'RESERVED': 'محجوزة',
        'QUEUED': 'في قائمة الانتظار',
        'PENDING': 'معلقة',
        'CANCELLED': 'ملغاة',
      };
      final englishStatuses = <String, String>{
        'ACTIVE': 'Active',
        'TRIALING': 'Trial',
        'INCOMPLETE': 'Incomplete',
        'PAST_DUE': 'Past due',
        'PAUSED': 'Paused',
        'SUSPENDED': 'Suspended',
        'CANCELED': 'Canceled',
        'EXPIRED': 'Expired',
        'PAID': 'Paid',
        'OPEN': 'Open',
        'PARTIALLY_PAID': 'Partially paid',
        'VOID': 'Void',
        'VERIFIED': 'Verified',
        'PENDING_REVIEW': 'Pending review',
        'FAILED': 'Failed',
        'REJECTED': 'Rejected',
        'REFUNDED': 'Refunded',
        'PARTIALLY_REFUNDED': 'Partially refunded',
        'COMPLETED': 'Completed',
        'PENDING_APPROVAL': 'Pending approval',
        'RESERVED': 'Reserved',
        'QUEUED': 'Queued',
        'PENDING': 'Pending',
        'CANCELLED': 'Canceled',
      };
      return DocumentTextValue(
        (isArabic ? statuses : englishStatuses)[value] ?? value,
      );
    }
    return DocumentTextValue(value?.toString() ?? '—');
  }

  String _englishLabel(String key) =>
      const <String, String>{
        'record_count': 'Record count',
        'active_subscriptions': 'Active subscriptions',
        'trialing_subscriptions': 'Trial subscriptions',
        'past_due_subscriptions': 'Past-due subscriptions',
        'canceled_subscriptions': 'Canceled subscriptions',
        'trial_eligible': 'Eligible trials',
        'trial_reserved': 'Reserved trials',
        'pending_approval': 'Pending approval',
        'trial_started': 'Started trials',
        'trial_completed': 'Completed trials',
        'conversion_invoice_issued': 'Conversion invoices issued',
        'paid_conversion': 'Paid conversions',
        'expired_without_conversion': 'Expired without conversion',
        'rejected': 'Rejected',
        'revoked': 'Revoked',
        'eligible_to_reserved_percent': 'Eligibility-to-reservation rate',
        'reserved_to_started_percent': 'Reservation-to-start rate',
        'started_to_completed_percent': 'Start-to-completion rate',
        'completed_to_invoice_percent': 'Completion-to-invoice rate',
        'invoice_to_paid_percent': 'Invoice-to-payment rate',
        'trial_conversion_percent': 'Trial conversion rate',
        'mrr_minor': 'Monthly recurring revenue (minor units)',
        'arr_minor': 'Annual recurring revenue (minor units)',
        'invoiced_minor': 'Invoiced amount (minor units)',
        'credited_minor': 'Credited amount (minor units)',
        'outstanding_minor': 'Outstanding amount (minor units)',
        'gross_collected_minor': 'Gross collections (minor units)',
        'refunded_minor': 'Refunded amount (minor units)',
        'net_collected_minor': 'Net collections (minor units)',
        'recognized_in_period_minor':
            'Revenue recognized in period (minor units)',
        'recognized_to_date_minor': 'Revenue recognized to date (minor units)',
        'deferred_revenue_minor': 'Deferred revenue (minor units)',
        'currency_code': 'Currency code',
        'currency_name': 'Currency name',
        'invoice_count': 'Invoice count',
        'status': 'Status',
        'event_type': 'Event type',
        'plan_name': 'Plan',
        'plan_key': 'Plan key',
        'invoice_number': 'Invoice number',
        'amount_minor': 'Amount (minor units)',
        'quantity': 'Quantity',
        'due_on': 'Due date',
        'issued_on': 'Issue date',
        'created_at': 'Created at',
        'occurred_at': 'Occurred at',
        'reserved_at': 'Reserved at',
        'started_at': 'Started at',
        'completed_at': 'Completed at',
        'name': 'Name',
        'email': 'Email',
      }[key] ??
      key.replaceAll('_', ' ');
  DocumentTextDirection _valueDirection(dynamic value, bool isArabic) =>
      value is num
      ? DocumentTextDirection.leftToRight
      : (isArabic
            ? DocumentTextDirection.rightToLeft
            : DocumentTextDirection.leftToRight);
  String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}
