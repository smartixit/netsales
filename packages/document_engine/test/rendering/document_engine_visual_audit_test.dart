import 'dart:io';

import 'package:document_engine/document_engine.dart';
import 'package:document_engine/document_engine_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/document_test_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PayvTextShapingProvider shapingProvider;

  setUpAll(() async {
    final faces = await loadDocumentEngineFontFaces(
      regularAssetPath: 'assets/fonts/IBM-Regular.ttf',
      thinAssetPath: 'assets/fonts/IBM-Thin.ttf',
      extraLightAssetPath: 'assets/fonts/IBM-ExtraLight.ttf',
      lightAssetPath: 'assets/fonts/IBM-Light.ttf',
      mediumAssetPath: 'assets/fonts/IBM-Medium.ttf',
      semiBoldAssetPath: 'assets/fonts/IBM-SemiBold.ttf',
      boldAssetPath: 'assets/fonts/IBM-Bold.ttf',
    );
    shapingProvider = PayvTextShapingProvider(
      faces[DocumentFontWeight.regular]!,
      languageTag: 'ar-YE',
      thinFontBytes: faces[DocumentFontWeight.thin],
      extraLightFontBytes: faces[DocumentFontWeight.extraLight],
      lightFontBytes: faces[DocumentFontWeight.light],
      mediumFontBytes: faces[DocumentFontWeight.medium],
      semiBoldFontBytes: faces[DocumentFontWeight.semiBold],
      boldFontBytes: faces[DocumentFontWeight.bold],
    );
  });

  test('renders a representative Arabic PDF for visual inspection', () async {
    final documentType = DocumentTypeId('report.summary');
    final template = DocumentTemplateDefinition(
      id: TemplateId('report.summary.visual-audit'),
      version: TemplateVersion(major: 1, minor: 0, patch: 0),
      documentTypeId: documentType,
      displayName: 'Executive financial report visual audit',
      supportedLocaleTags: const ['ar-YE'],
      capabilities: TemplateCapabilities({
        TemplateCapability.coverPage,
        TemplateCapability.repeatingHeader,
        TemplateCapability.repeatingFooter,
        TemplateCapability.pageNumbering,
        TemplateCapability.tables,
        TemplateCapability.metrics,
        TemplateCapability.charts,
        TemplateCapability.qrCodes,
        TemplateCapability.signatureArea,
        TemplateCapability.portraitPage,
      }),
      theme: documentTestTheme,
      pageProfile: DocumentPageProfile.a4Portrait(),
      layout: DocumentTemplateLayout.executive,
    );

    final rows = List<DocumentTableRow>.generate(18, (index) {
      final rowNumber = (index + 1).toString().padLeft(2, '0');
      final amount = ((index + 1) * 1250).toString();
      return DocumentTableRow(
        id: 'transaction-$rowNumber',
        cells: [
          DocumentTableCell(value: DocumentTextValue('INV-2026-$rowNumber')),
          DocumentTableCell(
            value: DocumentTextValue(
              index.isEven ? 'اشتراك شبكة' : 'تجديد خدمة',
            ),
          ),
          DocumentTableCell(value: DocumentDecimalValue('$amount.00')),
          DocumentTableCell(
            value: DocumentTextValue(index % 3 == 0 ? 'مدفوع' : 'قيد التسوية'),
          ),
        ],
      );
    });

    final snapshot = DocumentSnapshot(
      metadata: DocumentMetadata(
        id: DocumentId('visual-audit-ar-2026-12'),
        documentTypeId: documentType,
        title: 'تقرير الأداء المالي',
        subtitle: 'ملخص تنفيذي للفترة المحددة',
        reference: 'RPT-2026-1206-01',
        locale: DocumentLocale(
          languageTag: 'ar-YE',
          direction: DocumentTextDirection.rightToLeft,
        ),
        createdAt: DateTime.utc(2026, 12, 6, 12),
      ),
      sections: [
        DocumentSection(
          id: 'executive-summary',
          title: 'الملخص التنفيذي',
          nodes: [
            const DocumentParagraph(
              text: 'يعرض هذا المستند بيانات التقرير كما وردت من التطبيق المستهلك، دون إعادة احتساب أي قيمة مالية داخل محرك المستندات.',
              direction: DocumentTextDirection.rightToLeft,
            ),
            DocumentStatusBanner(
              label: 'التقرير معتمد للمراجعة',
              detail: 'تم إعداد هذه النسخة للعرض والطباعة',
              tone: DocumentStatusTone.success,
            ),
            DocumentInfoGrid(
              columns: 2,
              items: [
                DocumentInfoItem(
                  label: 'الجهة',
                  value: const DocumentTextValue('شبكة النور'),
                ),
                DocumentInfoItem(
                  label: 'مرجع التقرير',
                  value: const DocumentTextValue('RPT-2026-1206-01'),
                ),
                DocumentInfoItem(
                  label: 'تاريخ الإصدار',
                  value: DocumentDateTimeValue(\n                    DateTime.utc(2026, 12, 6),\n                    displayValue: '6 ديسمبر 2026',\n                  ),
                ),
                DocumentInfoItem(
                  label: 'النطاق',
                  value: const DocumentTextValue('جميع نقاط البيع'),
                ),
              ],
            ),
            DocumentMetricGrid(
              columns: 3,
              metrics: [
                DocumentMetric(
                  label: 'إجمالي المبيعات',
                  value: DocumentDecimalValue('125000.00'),
                  caption: 'ر.ي',
                ),
                DocumentMetric(
                  label: 'عدد العمليات',
                  value: const DocumentIntegerValue(248),
                  caption: 'عملية',
                ),
                DocumentMetric(
                  label: 'الرصيد المستحق',
                  value: DocumentDecimalValue('18750.00'),
                  caption: 'ر.ي',
                ),
              ],
            ),
            DocumentHeading(text: 'اتجاه المبيعات', level: 2),
            DocumentChart(
              title: 'الأداء خلال الأشهر الأخيرة',
              subtitle: 'القيم المقدمة من مصدر التقرير',
              type: DocumentChartType.line,
              series: [
                DocumentChartSeries(
                  id: 'sales',
                  label: 'المبيعات',
                  points: [
                    DocumentChartPoint(label: 'سبتمبر', value: 74),
                    DocumentChartPoint(label: 'أكتوبر', value: 92),
                    DocumentChartPoint(label: 'نوفمبر', value: 86),
                    DocumentChartPoint(label: 'ديسمبر', value: 125),
                  ],
                ),
              ],
            ),
            DocumentHeading(text: 'تفاصيل العمليات', level: 2),
            DocumentTable(
              columns: [
                DocumentTableColumn(id: 'reference', label: 'المرجع'),
                DocumentTableColumn(id: 'description', label: 'البيان'),
                DocumentTableColumn(
                  id: 'amount',
                  label: 'المبلغ (ر.ي)',
                  alignment: DocumentCellAlignment.trailing,
                ),
                DocumentTableColumn(id: 'status', label: 'الحالة'),
              ],
              rows: rows,
              style: DocumentTableStyle(
                stripedRows: true,
                compact: true,
                showBorders: true,
                columnWeights: const [1.2, 1.8, 1.0, 1.0],
              ),
            ),
            const DocumentPageBreak(),
            DocumentHeading(text: 'ملخص التسوية المالية', level: 2),
            DocumentFinancialSummary(
              title: 'المبالغ حسب حالة التسوية',
              lines: [
                DocumentFinancialLine(
                  label: 'إجمالي المستحقات',
                  value: DocumentDecimalValue('125000.00'),
                  emphasis: DocumentFinancialEmphasis.secondary,
                  note: 'القيمة الواردة من مصدر التقرير',
                ),
                DocumentFinancialLine(
                  label: 'المبالغ المحصلة',
                  value: DocumentDecimalValue('106250.00'),
                ),
                DocumentFinancialLine(
                  label: 'الرصيد المتبقي',
                  value: DocumentDecimalValue('18750.00'),
                  emphasis: DocumentFinancialEmphasis.outstanding,
                ),
                DocumentFinancialLine(
                  label: 'الإجمالي',
                  value: DocumentDecimalValue('125000.00'),
                  emphasis: DocumentFinancialEmphasis.total,
                ),
              ],
            ),
            DocumentCallout(
              title: 'ملاحظة للمراجعة',
              body: 'تعكس القيم والأوصاف الواردة في المستند البيانات التي زوّد بها التطبيق المستهلك. لا يجري محرك المستندات أي تسوية أو تجميع مالي.',
              tone: DocumentStatusTone.info,
            ),
            DocumentDivider(),
            DocumentSignatureArea(
              label: 'اعتماد المسؤول المالي',
              signerName: 'فريق الحسابات',
              roleLabel: 'المراجعة المالية',
              approvalReference: 'APR-2026-1206',
            ),
            DocumentQrCode(
              payload: 'https://netsales.example/reports/RPT-2026-1206-01',
              caption: 'رمز التحقق من المستند',
              sizePoints: 76,
            ),
          ],
        ),
      ],
    );

    final options = DocumentRenderOptions(
      generatedAt: DateTime.utc(2026, 12, 6, 12),
      showPageNumbers: true,
      headerText: 'NetSales  |  التقارير المالية',
      footerText: 'نسخة داخلية — للاستخدام المصرح به فقط',
      firstPageFooterText: 'FIRST CONTENT PAGE',
      coverPage: true,
      coverTitle: 'تقرير الأداء المالي',
      coverSubtitle: 'ملخص تنفيذي للفترة المحددة',
      reportCategory: 'تقارير مالية',
      reportingPeriod: 'ديسمبر 2026',
      reportReferenceCode: 'RPT-2026-1206-01',
      documentClassification: 'داخلي',
      coverMetadata: const {
        'الجهة': 'شبكة النور',
        'الفترة': 'ديسمبر 2026',
        'النطاق': 'جميع نقاط البيع',
      },
      maxPages: 8,
      branding: DocumentBranding(
        organizationName: 'شبكة النور',
        tagline: 'حلول أعمال وتقارير مالية',
        systemName: 'NetSales',
        systemBadgeText: 'NETSALES  |  نت سيلز',
        footerAttribution: 'تم إنشاء هذا المستند بواسطة نظام NetSales',
      ),
    );

    final renderDiagnostics = <String>[];
    final result = await PdfDocumentRenderer(
      textShapingProvider: shapingProvider,
      onRenderError: (error, stackTrace) {
        renderDiagnostics.add('$error\\n$stackTrace');
      },
    ).render(snapshot: snapshot, template: template, options: options);

    expect(
      result,
      isA<DocumentRenderSuccess>(),
      reason: result is DocumentRenderFailure
          ? [
              '${result.code.name}: ${result.message}',
              ...renderDiagnostics,
            ].join('\\n')
          : null,
    );

    final artifact = (result as DocumentRenderSuccess).artifact;
    expect(artifact.bytes.take(5), [37, 80, 68, 70, 45]);
    expect(artifact.pageCount, greaterThan(1));

    final outputDirectory = Directory('build/document-engine-visual-audit');
    await outputDirectory.create(recursive: true);
    final outputFile = File(
      '${outputDirectory.path}/netsales-arabic-executive-report.pdf',
    );
    await outputFile.writeAsBytes(artifact.bytes, flush: true);

    expect(await outputFile.length(), artifact.byteLength);
    final metadataFile = File(
      '${outputDirectory.path}/netsales-arabic-executive-report.metadata.txt',
    );
    await metadataFile.writeAsString(
      'pdf_sha256=${artifact.sha256}\npdf_page_count=${artifact.pageCount}\n',
      flush: true,
    );
    // These stable details make it possible to identify the exact PDF reviewed.
    // ignore: avoid_print
    print('VISUAL_AUDIT_PDF=${outputFile.path}');
    // ignore: avoid_print
    print('VISUAL_AUDIT_SHA256=${artifact.sha256}');
    // ignore: avoid_print
    print('VISUAL_AUDIT_PAGE_COUNT=${artifact.pageCount}');
  });
}
