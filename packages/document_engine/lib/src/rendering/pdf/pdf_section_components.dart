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
      margin: pw.EdgeInsets.only(
        top: tokens.theme.spacing.sectionGap,
        bottom: tokens.theme.spacing.blockGap,
      ),
      padding: pw.EdgeInsets.symmetric(
        horizontal: tokens.theme.spacing.cardPadding,
        vertical: tokens.theme.spacing.elementGap,
      ),
      decoration: pw.BoxDecoration(
        gradient: pw.LinearGradient(
          colors: [tokens.primary, tokens.secondary],
          begin: isRtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
          end: isRtl ? pw.Alignment.centerLeft : pw.Alignment.centerRight,
        ),
        borderRadius: const pw.BorderRadius.only(
          topLeft: pw.Radius.circular(tokens.theme.radius.section),
          topRight: pw.Radius.circular(tokens.theme.radius.section),
        ),
      ),
      child: buildText(
        title,
        direction: _dir,
        fontWeight: DocumentFontWeight.bold,
        style: pw.TextStyle(
          fontSize: tokens.theme.typography.sectionSize,
          color: tokens.white,
        ),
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
      margin: pw.EdgeInsets.symmetric(vertical: tokens.theme.spacing.elementGap),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        border: pw.Border.all(
          color: tokens.border,
          width: tokens.theme.tables.borderWidth,
        ),
        borderRadius: pw.BorderRadius.all(
          pw.Radius.circular(tokens.theme.radius.card),
        ),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Container(
            height: tokens.theme.metrics.accentBarHeight,
            decoration: pw.BoxDecoration(
              color: accentColor,
              borderRadius: const pw.BorderRadius.vertical(
                top: pw.Radius.circular(tokens.theme.radius.card),
              ),
            ),
          ),
          pw.Padding(
            padding: pw.EdgeInsets.all(tokens.theme.spacing.cardPadding),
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
                    pw.SizedBox(width: tokens.theme.spacing.elementGap),
                    pw.Expanded(
                      child: buildText(
                        label,
                        direction: _dir,
                        fontWeight: DocumentFontWeight.medium,
                        style: pw.TextStyle(
                          fontSize: tokens.theme.metrics.labelSize,
                          color: tokens.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: tokens.theme.metrics.labelValueGap),
                buildText(
                  value,
                  direction: DocumentTextDirection.auto,
                  fontWeight: DocumentFontWeight.bold,
                  style: pw.TextStyle(
                    fontSize: tokens.theme.metrics.valueSize,
                    color: tokens.textPrimary,
                  ),
                ),
                if (caption != null)
                  pw.Padding(
                    padding: pw.EdgeInsets.only(top: tokens.theme.spacing.elementGap),
                    child: buildText(
                      caption,
                      direction: _dir,
                      fontWeight: DocumentFontWeight.regular,
                      style: pw.TextStyle(
                        fontSize: tokens.theme.metrics.captionSize,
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
    final compact = style.compact ?? tokens.theme.tables.compactRows;
    final stripedRows = style.stripedRows ?? tokens.theme.tables.stripedRows;
    final showBorders = style.showBorders ?? tokens.theme.tables.showBorders;
    final headerColor = style.headerColor == null
        ? tokens.theme.tables.headerBackground
        : style.headerColor!;
    final alternateRowColor = style.alternateRowColor == null
        ? tokens.theme.tables.alternateRowBackground
        : style.alternateRowColor!;
    final tableRows = <pw.TableRow>[
      pw.TableRow(
        repeat: true,
        decoration: pw.BoxDecoration(
          color: PdfThemeTokens.parseHex(headerColor),
          borderRadius: pw.BorderRadius.only(
            topLeft: pw.Radius.circular(tokens.theme.radius.table),
            topRight: pw.Radius.circular(tokens.theme.radius.table),
          ),
        ),
        children: [
          for (final column in columns)
            _buildTableCell(
              text: column.label,
              alignment: column.alignment,
              isHeader: true,
              compact: compact,
              direction: _dir,
            ),
        ],
      ),
      for (var rowIdx = 0; rowIdx < rows.length; rowIdx++)
        pw.TableRow(
          decoration: stripedRows && rowIdx.isOdd
              ? pw.BoxDecoration(color: PdfThemeTokens.parseHex(alternateRowColor))
              : pw.BoxDecoration(color: tokens.surface),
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
      border: showBorders
          ? pw.TableBorder(
              horizontalInside: pw.BorderSide(
                color: tokens.borderLight,
                width: tokens.theme.tables.borderWidth,
              ),
              left: pw.BorderSide.none,
              right: pw.BorderSide.none,
              top: pw.BorderSide.none,
              bottom: pw.BorderSide(
                color: tokens.primary,
                width: tokens.theme.tables.borderWidth,
              ),
            )
          : null,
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
        horizontal: tokens.theme.tables.horizontalPadding,
        vertical: tokens.theme.tables.verticalPadding,
      ),
      child: buildText(
        text,
        textAlign: textAlign,
        direction: direction,
        fontWeight: isHeader
            ? DocumentFontWeight.bold
            : DocumentFontWeight.regular,
        style: pw.TextStyle(
          fontSize: isHeader
              ? tokens.theme.tables.headerFontSize
              : tokens.theme.tables.cellFontSize,
          color: isHeader
              ? PdfThemeTokens.parseHex(tokens.theme.tables.headerText)
              : PdfThemeTokens.parseHex(tokens.theme.tables.cellText),
        ),
      ),
    );
  }
}
