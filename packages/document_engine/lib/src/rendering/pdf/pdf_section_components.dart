import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../document/document_locale.dart';
import '../../document/document_node.dart';
import 'document_font_weight.dart';
import 'pdf_chrome_builder.dart';
import 'pdf_theme_tokens.dart';

/// Shared visual adapters for document section titles, KPIs, and tables.
final class PdfSectionComponents {
  const PdfSectionComponents({
    required this.tokens,
    required this.buildText,
    required this.isRtl,
  });

  final PdfThemeTokens tokens;
  final PdfShapedTextFn buildText;
  final bool isRtl;

  DocumentTextDirection get _dir => isRtl
      ? DocumentTextDirection.rightToLeft
      : DocumentTextDirection.leftToRight;

  pw.Widget buildSectionTitleBar(String title) {
    final theme = tokens.theme;
    return pw.Container(
      width: double.infinity,
      margin: pw.EdgeInsets.only(
        top: theme.spacing.sectionGap,
        bottom: theme.spacing.blockGap,
      ),
      padding: pw.EdgeInsets.symmetric(
        horizontal: theme.spacing.cardPadding,
        vertical: theme.spacing.elementGap + 2,
      ),
      decoration: pw.BoxDecoration(
        gradient: pw.LinearGradient(
          colors: [tokens.primary, tokens.secondary],
          begin: isRtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
          end: isRtl ? pw.Alignment.centerLeft : pw.Alignment.centerRight,
        ),
        borderRadius: pw.BorderRadius.only(
          topLeft: pw.Radius.circular(theme.radius.section),
          topRight: pw.Radius.circular(theme.radius.section),
        ),
      ),
      child: buildText(
        title,
        direction: _dir,
        fontWeight: DocumentFontWeight.bold,
        style: pw.TextStyle(
          fontSize: theme.typography.sectionSize,
          color: tokens.white,
        ),
      ),
    );
  }

  pw.Widget buildKpiCard({
    required String label,
    required String value,
    String? caption,
    required PdfColor accentColor,
  }) {
    final theme = tokens.theme;
    return pw.Container(
      margin: pw.EdgeInsets.symmetric(vertical: theme.spacing.elementGap / 2),
      decoration: pw.BoxDecoration(
        color: tokens.surface,
        border: pw.Border.all(
          color: tokens.border,
          width: theme.tables.borderWidth,
        ),
        borderRadius: pw.BorderRadius.all(
          pw.Radius.circular(theme.radius.card),
        ),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Container(
            height: theme.metrics.accentBarHeight,
            decoration: pw.BoxDecoration(
              color: accentColor,
              borderRadius: pw.BorderRadius.only(
                topLeft: pw.Radius.circular(theme.radius.card),
                topRight: pw.Radius.circular(theme.radius.card),
              ),
            ),
          ),
          pw.Padding(
            padding: pw.EdgeInsets.all(theme.spacing.cardPadding),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                pw.Row(
                  children: [
                    pw.Container(
                      width: theme.metrics.iconSize / 2,
                      height: theme.metrics.iconSize / 2,
                      decoration: pw.BoxDecoration(
                        color: accentColor,
                        shape: pw.BoxShape.circle,
                      ),
                    ),
                    pw.SizedBox(width: theme.spacing.elementGap),
                    pw.Expanded(
                      child: buildText(
                        label,
                        direction: _dir,
                        fontWeight: DocumentFontWeight.medium,
                        style: pw.TextStyle(
                          fontSize: theme.metrics.labelSize,
                          color: tokens.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: theme.metrics.labelValueGap),
                buildText(
                  value,
                  direction: DocumentTextDirection.auto,
                  fontWeight: DocumentFontWeight.bold,
                  style: pw.TextStyle(
                    fontSize: theme.metrics.valueSize,
                    color: tokens.textPrimary,
                  ),
                ),
                if (caption != null)
                  pw.Padding(
                    padding: pw.EdgeInsets.only(
                      top: theme.spacing.elementGap,
                    ),
                    child: buildText(
                      caption,
                      direction: _dir,
                      fontWeight: DocumentFontWeight.regular,
                      style: pw.TextStyle(
                        fontSize: theme.metrics.captionSize,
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

  pw.Widget buildTable({
    required List<DocumentTableColumn> columns,
    required List<DocumentTableRow> rows,
    required DocumentTableStyle style,
    required String Function(dynamic value) formatValue,
  }) {
    final theme = tokens.theme;
    final weights = style.columnWeights;
    final compact = style.compact ?? theme.tables.compactRows;
    final stripedRows = style.stripedRows ?? theme.tables.stripedRows;
    final showBorders = style.showBorders ?? theme.tables.showBorders;
    final headerColor = style.headerColor ?? theme.tables.headerBackground;
    final alternateRowColor =
        style.alternateRowColor ?? theme.tables.alternateRowBackground;
    final tableRows = <pw.TableRow>[
      pw.TableRow(
        repeat: true,
        decoration: pw.BoxDecoration(
          color: PdfThemeTokens.parseHex(headerColor),
          borderRadius: pw.BorderRadius.only(
            topLeft: pw.Radius.circular(theme.radius.table),
            topRight: pw.Radius.circular(theme.radius.table),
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
      for (var rowIndex = 0; rowIndex < rows.length; rowIndex++)
        pw.TableRow(
          decoration: stripedRows && rowIndex.isOdd
              ? pw.BoxDecoration(
                  color: PdfThemeTokens.parseHex(alternateRowColor),
                )
              : pw.BoxDecoration(color: tokens.surface),
          children: [
            for (var columnIndex = 0;
                columnIndex < rows[rowIndex].cells.length;
                columnIndex++)
              _buildTableCell(
                text: formatValue(rows[rowIndex].cells[columnIndex].value),
                alignment: columns[columnIndex].alignment,
                isHeader: false,
                compact: compact,
                direction:
                    rows[rowIndex].cells[columnIndex].direction ??
                    DocumentTextDirection.auto,
              ),
          ],
        ),
    ];

    return pw.Table(
      border: showBorders
          ? pw.TableBorder(
              horizontalInside: pw.BorderSide(
                color: PdfThemeTokens.parseHex(theme.tables.border),
                width: theme.tables.borderWidth,
              ),
              left: pw.BorderSide.none,
              right: pw.BorderSide.none,
              top: pw.BorderSide.none,
              bottom: pw.BorderSide(
                color: tokens.primary,
                width: theme.tables.borderWidth,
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
    final theme = tokens.theme;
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
        horizontal: compact
            ? theme.tables.horizontalPadding * 0.8
            : theme.tables.horizontalPadding,
        vertical: isHeader
            ? theme.tables.verticalPadding
            : compact
                ? theme.tables.verticalPadding * 0.8
                : theme.tables.verticalPadding,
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
              ? theme.typography.tableHeaderSize
              : theme.typography.tableCellSize,
          color: isHeader
              ? PdfThemeTokens.parseHex(theme.tables.headerText)
              : PdfThemeTokens.parseHex(theme.tables.cellText),
        ),
      ),
    );
  }
}
