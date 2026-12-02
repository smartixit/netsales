import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../document/document_locale.dart';
import '../../document/document_node.dart';
import 'document_font_weight.dart';
import 'pdf_chrome_builder.dart';
import 'pdf_theme_tokens.dart';

/// Builds enterprise-grade body components for PDF documents:
/// gradient section title bars, top-ribbon KPI cards, and borderless-side
/// financial tables with rounded headers.
final class PdfSectionComponents {
  const PdfSectionComponents({
    required this.tokens,
    required this.buildText,
    required this.isRtl,
  });

  final PdfThemeTokens tokens;
  final PdfShapedTextFn buildText;
  final bool isRtl;

  DocumentTextDirection get _dir =>
      isRtl ? DocumentTextDirection.rightToLeft : DocumentTextDirection.leftToRight;

  /// Gradient section title bar with rounded top corners.
  pw.Widget buildSectionTitleBar(String title) {
    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(top: 14, bottom: 8),
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: pw.BoxDecoration(
        gradient: pw.LinearGradient(
          colors: [tokens.primary, tokens.secondary],
          begin: isRtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
          end: isRtl ? pw.Alignment.centerLeft : pw.Alignment.centerRight,
        ),
        borderRadius: const pw.BorderRadius.only(
          topLeft: pw.Radius.circular(6),
          topRight: pw.Radius.circular(6),
        ),
      ),
      child: buildText(
        title,
        direction: _dir,
        fontWeight: DocumentFontWeight.bold,
        style: const pw.TextStyle(fontSize: 11, color: PdfColors.white),
      ),
    );
  }

  /// KPI card with a 3.5pt top accent ribbon, dot indicator, and crisp value.
  pw.Widget buildKpiCard({
    required String label,
    required String value,
    String? caption,
    required PdfColor accentColor,
  }) {
    return pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 4),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        border: pw.Border.all(color: tokens.border, width: 0.8),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Container(
            height: 3.5,
            decoration: pw.BoxDecoration(
              color: accentColor,
              borderRadius: const pw.BorderRadius.vertical(
                top: pw.Radius.circular(7.2),
              ),
            ),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                pw.Row(
                  children: [
                    pw.Container(
                      width: 5,
                      height: 5,
                      decoration: pw.BoxDecoration(
                        color: accentColor,
                        shape: pw.BoxShape.circle,
                      ),
                    ),
                    pw.SizedBox(width: 5),
                    pw.Expanded(
                      child: buildText(
                        label,
                        direction: _dir,
                        fontWeight: DocumentFontWeight.medium,
                        style: pw.TextStyle(
                          fontSize: 8.5,
                          color: tokens.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 6),
                buildText(
                  value,
                  direction: DocumentTextDirection.auto,
                  fontWeight: DocumentFontWeight.bold,
                  style: pw.TextStyle(
                    fontSize: 13.5,
                    color: tokens.textPrimary,
                  ),
                ),
                if (caption != null)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 3),
                    child: buildText(
                      caption,
                      direction: _dir,
                      fontWeight: DocumentFontWeight.regular,
                      style: pw.TextStyle(
                        fontSize: 7.5,
                        color: tokens.textMuted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Borderless-side financial table with rounded header and clean horizontal rules.
  pw.Widget buildTable({
    required List<DocumentTableColumn> columns,
    required List<DocumentTableRow> rows,
    required DocumentTableStyle style,
    required String Function(dynamic value) formatValue,
  }) {
    final weights = style.columnWeights;
    final tableRows = <pw.TableRow>[
      pw.TableRow(
        repeat: true,
        decoration: pw.BoxDecoration(
          color: tokens.deepPrimary,
          borderRadius: const pw.BorderRadius.only(
            topLeft: pw.Radius.circular(6),
            topRight: pw.Radius.circular(6),
          ),
        ),
        children: [
          for (final column in columns)
            _buildTableCell(
              text: column.label,
              alignment: column.alignment,
              isHeader: true,
              compact: style.compact,
              direction: _dir,
            ),
        ],
      ),
      for (var rowIdx = 0; rowIdx < rows.length; rowIdx++)
        pw.TableRow(
          decoration: style.stripedRows && rowIdx.isOdd
              ? pw.BoxDecoration(color: tokens.surfaceAlt)
              : const pw.BoxDecoration(color: PdfColors.white),
          children: [
            for (var colIdx = 0; colIdx < rows[rowIdx].cells.length; colIdx++)
              _buildTableCell(
                text: formatValue(rows[rowIdx].cells[colIdx].value),
                alignment: columns[colIdx].alignment,
                isHeader: false,
                compact: style.compact,
                direction:
                    rows[rowIdx].cells[colIdx].direction ??
                    DocumentTextDirection.auto,
              ),
          ],
        ),
    ];

    return pw.Table(
      border: pw.TableBorder(
        horizontalInside: pw.BorderSide(color: tokens.borderLight, width: 0.4),
        left: pw.BorderSide.none,
        right: pw.BorderSide.none,
        top: pw.BorderSide.none,
        bottom: pw.BorderSide(color: tokens.primary, width: 0.8),
      ),
      columnWidths: weights == null
          ? null
          : {
              for (var index = 0; index < weights.length; index++)
                index: pw.FlexColumnWidth(weights[index]),
            },
      children: tableRows,
    );
  }

  pw.Widget _buildTableCell({
    required String text,
    required DocumentCellAlignment alignment,
    required bool isHeader,
    required bool compact,
    required DocumentTextDirection direction,
  }) {
    final textAlign = switch (alignment) {
      DocumentCellAlignment.leading =>
        isRtl ? pw.TextAlign.right : pw.TextAlign.left,
      DocumentCellAlignment.center => pw.TextAlign.center,
      DocumentCellAlignment.trailing ||
      DocumentCellAlignment.decimal =>
        isRtl ? pw.TextAlign.left : pw.TextAlign.right,
    };

    return pw.Padding(
      padding: pw.EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: isHeader ? 8 : (compact ? 5.5 : 7),
      ),
      child: buildText(
        text,
        textAlign: textAlign,
        direction: direction,
        fontWeight: isHeader
            ? DocumentFontWeight.bold
            : DocumentFontWeight.regular,
        style: pw.TextStyle(
          fontSize: isHeader ? 8.5 : 8,
          color: isHeader ? PdfColors.white : tokens.textPrimary,
        ),
      ),
    );
  }
}
