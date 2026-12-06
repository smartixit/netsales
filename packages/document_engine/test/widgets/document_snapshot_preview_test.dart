import 'package:document_engine/document_engine.dart';
import 'package:document_engine/document_engine_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/document_test_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final documentType = DocumentTypeId('preview.sample');
  final template = DocumentTemplateDefinition(
    id: TemplateId('preview.sample.executive'),
    version: TemplateVersion(major: 1, minor: 0, patch: 0),
    documentTypeId: documentType,
    displayName: 'Executive document',
    supportedLocaleTags: const ['en', 'ar'],
    capabilities: TemplateCapabilities({
      TemplateCapability.tables,
      TemplateCapability.metrics,
      TemplateCapability.charts,
      TemplateCapability.images,
      TemplateCapability.qrCodes,
      TemplateCapability.signatures,
      TemplateCapability.portraitPage,
    }),
    theme: documentTestTheme,
    pageProfile: DocumentPageProfile.a4Portrait(),
    layout: DocumentTemplateLayout.executive,
  );

  DocumentSnapshot createSnapshot({
    DocumentTextDirection direction = DocumentTextDirection.leftToRight,
  }) {
    return DocumentSnapshot(
      metadata: DocumentMetadata(
        id: DocumentId('preview-001'),
        documentTypeId: documentType,
        title: 'Quarterly performance',
        subtitle: 'Executive overview',
        reference: 'REP-2026-001',
        locale: DocumentLocale(
          languageTag: direction == DocumentTextDirection.rightToLeft
              ? 'ar'
              : 'en',
          direction: direction,
        ),
        createdAt: DateTime.utc(2026, 12, 6),
      ),
      sections: [
        DocumentSection(
          id: 'overview',
          title: 'Performance overview',
          nodes: [
            const DocumentParagraph(
              text: 'This paragraph is supplied by the host application.',
            ),
            DocumentHeading(text: 'Key indicators', level: 2),
            DocumentMetricGrid(
              columns: 2,
              metrics: [
                DocumentMetric(
                  label: 'Gross sales',
                  value: DocumentDecimalValue('1250.50'),
                  caption: 'Server calculated',
                ),
                DocumentMetric(
                  label: 'Orders',
                  value: DocumentIntegerValue(42),
                ),
              ],
            ),
            DocumentTable(
              columns: [
                DocumentTableColumn(id: 'period', label: 'Period'),
                DocumentTableColumn(
                  id: 'amount',
                  label: 'Amount',
                  alignment: DocumentCellAlignment.trailing,
                ),
              ],
              rows: [
                DocumentTableRow(
                  id: 'row-1',
                  cells: [
                    const DocumentTableCell(
                      value: DocumentTextValue('December'),
                    ),
                    DocumentTableCell(
                      value: DocumentDecimalValue('1250.50'),
                    ),
                  ],
                ),
              ],
            ),
            DocumentChart(
              title: 'Monthly sales',
              type: DocumentChartType.bar,
              series: [
                DocumentChartSeries(
                  id: 'sales',
                  label: 'Sales',
                  points: [
                    DocumentChartPoint(label: 'Oct', value: 8),
                    DocumentChartPoint(label: 'Nov', value: 12),
                    DocumentChartPoint(label: 'Dec', value: 15),
                  ],
                ),
              ],
            ),
            DocumentInfoGrid(
              columns: 2,
              items: [
                DocumentInfoItem(
                  label: 'Account',
                  value: const DocumentTextValue('North branch'),
                ),
                DocumentInfoItem(
                  label: 'Reference',
                  value: const DocumentTextValue('NET-001'),
                ),
              ],
            ),
            DocumentStatusBanner(
              label: 'Approved',
              tone: DocumentStatusTone.success,
              detail: 'Approval state is supplied by the host.',
            ),
            DocumentFinancialSummary(
              title: 'Financial summary',
              lines: [
                DocumentFinancialLine(
                  label: 'Subtotal',
                  value: DocumentDecimalValue('1000.00'),
                ),
                DocumentFinancialLine(
                  label: 'Total',
                  value: DocumentDecimalValue('1250.50'),
                  emphasis: DocumentFinancialEmphasis.total,
                ),
              ],
            ),
            DocumentCallout(
              title: 'Note',
              body: 'This callout is rendered from the same semantic node.',
            ),
            DocumentDivider(),
            const DocumentPageBreak(),
          ],
        ),
      ],
    );
  }

  testWidgets('renders semantic document nodes using the selected template', (
    tester,
  ) async {
    final snapshot = createSnapshot();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 760,
          height: 1100,
          child: DocumentSnapshotPreview(
            snapshot: snapshot,
            template: template,
            branding: DocumentBranding(
              organizationName: 'Northstar Labs',
              tagline: 'Business reporting',
            ),
          ),
        ),
      ),
    );

    expect(find.text('Quarterly performance'), findsOneWidget);
    expect(find.text('Performance overview'), findsOneWidget);
    expect(find.text('Gross sales'), findsOneWidget);
    expect(find.text('1250.50'), findsWidgets);
    expect(find.text('Monthly sales'), findsOneWidget);
    expect(find.text('Financial summary'), findsOneWidget);
    expect(find.text('Approved'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('respects the explicit RTL direction from the snapshot', (
    tester,
  ) async {
    final snapshot = createSnapshot(
      direction: DocumentTextDirection.rightToLeft,
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 760,
          height: 1100,
          child: DocumentSnapshotPreview(
            snapshot: snapshot,
            template: template,
          ),
        ),
      ),
    );

    final preview = tester.widget<Directionality>(
      find.descendant(
        of: find.byType(DocumentSnapshotPreview),
        matching: find.byType(Directionality),
      ).first,
    );
    expect(preview.textDirection, TextDirection.rtl);
    expect(find.text('فاصل صفحة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders QR and signature finishing nodes', (tester) async {
    final snapshot = DocumentSnapshot(
      metadata: DocumentMetadata(
        id: DocumentId('preview-finishing'),
        documentTypeId: documentType,
        title: 'Finishing components',
        locale: DocumentLocale(
          languageTag: 'en',
          direction: DocumentTextDirection.leftToRight,
        ),
      ),
      sections: [
        DocumentSection(
          id: 'finishing',
          nodes: [
            DocumentQrCode(payload: 'https://netsales.example/document/001'),
            DocumentSignatureArea(
              label: 'Prepared by',
              signerName: 'Finance team',
              roleLabel: 'Accountant',
              approvalReference: 'APR-001',
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 760,
          height: 1100,
          child: DocumentSnapshotPreview(
            snapshot: snapshot,
            template: template,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Prepared by'), findsOneWidget);
    expect(find.text('Finance team'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
