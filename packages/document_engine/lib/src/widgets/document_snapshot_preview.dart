import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';

import '../document/document_branding.dart';
import '../document/document_locale.dart';
import '../document/document_metadata.dart';
import '../document/document_node.dart';
import '../document/document_section.dart';
import '../document/document_snapshot.dart';
import '../document/document_theme_definition.dart';
import '../document/document_value.dart';
import '../rendering/document_page_profile.dart';
import '../templates/document_template_definition.dart';

/// Responsive Flutter rendering of the semantic document snapshot.
///
/// This view intentionally previews document content and visual identity; it
/// does not create a PDF or claim to reproduce PDF pagination. The selected
/// template and its page geometry are used for scale, typography, spacing,
/// colors, and component styling. [DocumentArtifactPreview] remains the
/// authoritative preview of final PDF pages.
class DocumentSnapshotPreview extends StatelessWidget {
  const DocumentSnapshotPreview({
    required this.snapshot,
    required this.template,
    this.branding,
    this.padding = const EdgeInsets.all(16),
    this.maxPageWidth = 900,
    this.showDocumentChrome = true,
    super.key,
  }) : assert(maxPageWidth > 0);

  final DocumentSnapshot snapshot;
  final DocumentTemplateDefinition template;
  final DocumentBranding? branding;
  final EdgeInsets padding;
  final double maxPageWidth;
  final bool showDocumentChrome;

  @override
  Widget build(BuildContext context) {
    final theme = template.theme;
    final colors = theme.colors;
    final direction = _flutterDirection(snapshot.metadata.locale.direction);

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : maxPageWidth;
        final pageWidth = math.min(maxPageWidth, availableWidth).toDouble();
        final scale = pageWidth / template.pageProfile.widthPoints;
        final pageProfile = template.pageProfile;

        return ColoredBox(
          color: _documentColor(colors.canvas),
          child: SingleChildScrollView(
            padding: padding,
            child: Center(
              child: SizedBox(
                width: pageWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _documentColor(colors.surface),
                    borderRadius: BorderRadius.circular(
                      theme.radius.section * scale,
                    ),
                    border: Border.all(
                      color: _documentColor(colors.border),
                      width: math
                          .max(0.5, theme.tables.borderWidth * scale)
                          .toDouble(),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _documentColor(colors.textPrimary)
                            .withValues(alpha: 0.09),
                        blurRadius: 22 * scale,
                        offset: Offset(0, 7 * scale),
                      ),
                    ],
                  ),
                  child: Directionality(
                    textDirection: direction,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        pageProfile.marginLeft * scale,
                        pageProfile.marginTop * scale,
                        pageProfile.marginRight * scale,
                        pageProfile.marginBottom * scale,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showDocumentChrome)
                            _DocumentPreviewHeader(
                              metadata: snapshot.metadata,
                              branding: branding,
                              theme: theme,
                              scale: scale,
                            ),
                          for (final section in snapshot.sections)
                            _DocumentPreviewSection(
                              section: section,
                              theme: theme,
                              scale: scale,
                              defaultDirection:
                                  snapshot.metadata.locale.direction,
                            ),
                          if (showDocumentChrome)
                            _DocumentPreviewFooter(
                              metadata: snapshot.metadata,
                              branding: branding,
                              theme: theme,
                              scale: scale,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DocumentPreviewHeader extends StatelessWidget {
  const _DocumentPreviewHeader({
    required this.metadata,
    required this.branding,
    required this.theme,
    required this.scale,
  });

  final DocumentMetadata metadata;
  final DocumentBranding? branding;
  final DocumentThemeDefinition theme;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final colors = theme.colors;
    final typography = theme.typography;
    final chrome = theme.pageChrome;
    final spacing = theme.spacing;
    final logoBytes = branding?.logoBytes;

    return Padding(
      padding: EdgeInsets.only(bottom: spacing.sectionGap * scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: chrome.coverTopBandHeight * scale,
            decoration: BoxDecoration(
              color: _documentColor(colors.primary),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(theme.radius.section * scale),
              ),
            ),
          ),
          SizedBox(height: spacing.blockGap * scale),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (logoBytes != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                    theme.radius.badge * scale,
                  ),
                  child: Image.memory(
                    logoBytes,
                    width: chrome.runningHeaderLogoSize * scale,
                    height: chrome.runningHeaderLogoSize * scale,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
                SizedBox(width: chrome.runningHeaderGap * scale),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (branding != null)
                      Text(
                        branding!.organizationName,
                        style: _documentTextStyle(
                          theme: theme,
                          size: typography.labelSize * scale,
                          weight: typography.sectionWeight,
                          color: _documentColor(colors.textPrimary),
                        ),
                      ),
                    if (branding?.tagline != null)
                      Text(
                        branding!.tagline!,
                        style: _documentTextStyle(
                          theme: theme,
                          size: typography.captionSize * scale,
                          weight: typography.bodyWeight,
                          color: _documentColor(colors.textMuted),
                        ),
                      ),
                  ],
                ),
              ),
              if (branding?.systemBadgeText case final badgeText?)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: spacing.elementGap * scale,
                    vertical: spacing.elementGap * 0.55 * scale,
                  ),
                  decoration: BoxDecoration(
                    color: _documentColor(colors.surfaceSubtle),
                    borderRadius: BorderRadius.circular(
                      theme.radius.badge * scale,
                    ),
                  ),
                  child: Text(
                    badgeText,
                    style: _documentTextStyle(
                      theme: theme,
                      size: typography.captionSize * scale,
                      weight: typography.labelWeight,
                      color: _documentColor(colors.textSecondary),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: spacing.sectionGap * scale),
          Text(
            metadata.title,
            textAlign: TextAlign.start,
            style: _documentTextStyle(
              theme: theme,
              size: typography.displaySize * scale,
              weight: typography.displayWeight,
              color: _documentColor(colors.textPrimary),
            ),
          ),
          if (metadata.subtitle != null) ...[
            SizedBox(height: spacing.elementGap * scale),
            Text(
              metadata.subtitle!,
              style: _documentTextStyle(
                theme: theme,
                size: typography.bodySize * scale,
                weight: typography.bodyWeight,
                color: _documentColor(colors.textSecondary),
              ),
            ),
          ],
          if (metadata.reference != null) ...[
            SizedBox(height: spacing.elementGap * scale),
            Text(
              metadata.reference!,
              style: _documentTextStyle(
                theme: theme,
                size: typography.captionSize * scale,
                weight: typography.labelWeight,
                color: _documentColor(colors.textMuted),
              ),
            ),
          ],
          SizedBox(height: spacing.blockGap * scale),
          Container(
            height: theme.metrics.accentBarHeight * scale,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _documentColor(colors.primary),
                  _documentColor(colors.secondary),
                  _documentColor(colors.accent),
                ],
              ),
              borderRadius: BorderRadius.circular(theme.radius.badge * scale),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentPreviewFooter extends StatelessWidget {
  const _DocumentPreviewFooter({
    required this.metadata,
    required this.branding,
    required this.theme,
    required this.scale,
  });

  final DocumentMetadata metadata;
  final DocumentBranding? branding;
  final DocumentThemeDefinition theme;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final colors = theme.colors;
    final chrome = theme.pageChrome;
    final spacing = theme.spacing;

    return Padding(
      padding: EdgeInsets.only(top: spacing.sectionGap * scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: theme.tables.borderWidth * scale,
            color: _documentColor(colors.border),
          ),
          SizedBox(height: chrome.footerTopGap * scale),
          Row(
            children: [
              Expanded(
                child: Text(
                  branding?.systemName ?? metadata.documentTypeId.value,
                  style: _documentTextStyle(
                    theme: theme,
                    size: chrome.footerFontSize * scale,
                    weight: theme.typography.labelWeight,
                    color: _documentColor(colors.textMuted),
                  ),
                ),
              ),
              if (metadata.createdAt != null)
                Text(
                  metadata.createdAt!.toIso8601String(),
                  textAlign: TextAlign.end,
                  style: _documentTextStyle(
                    theme: theme,
                    size: chrome.footerFontSize * scale,
                    weight: theme.typography.bodyWeight,
                    color: _documentColor(colors.textMuted),
                  ),
                ),
            ],
          ),
          if (branding?.footerAttribution case final attribution?) ...[
            SizedBox(height: spacing.elementGap * scale),
            Text(
              attribution,
              style: _documentTextStyle(
                theme: theme,
                size: chrome.footerFontSize * scale,
                weight: theme.typography.bodyWeight,
                color: _documentColor(colors.textMuted),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DocumentPreviewSection extends StatelessWidget {
  const _DocumentPreviewSection({
    required this.section,
    required this.theme,
    required this.scale,
    required this.defaultDirection,
  });

  final DocumentSection section;
  final DocumentThemeDefinition theme;
  final double scale;
  final DocumentTextDirection defaultDirection;

  @override
  Widget build(BuildContext context) {
    final spacing = theme.spacing;
    final children = <Widget>[];

    if (section.title != null) {
      children.add(
        Container(
          margin: EdgeInsets.only(
            top: spacing.sectionGap * scale,
            bottom: spacing.blockGap * scale,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.cardPadding * scale,
            vertical: spacing.elementGap * scale,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _documentColor(theme.colors.primary),
                _documentColor(theme.colors.secondary),
              ],
            ),
            borderRadius: BorderRadius.circular(theme.radius.section * scale),
          ),
          child: Text(
            section.title!,
            style: _documentTextStyle(
              theme: theme,
              size: theme.typography.sectionSize * scale,
              weight: theme.typography.sectionWeight,
              color: _documentColor(theme.colors.white),
            ),
          ),
        ),
      );
    }

    for (final node in section.nodes) {
      children.add(
        Padding(
          padding: EdgeInsets.only(bottom: spacing.blockGap * scale),
          child: _DocumentPreviewNode(
            node: node,
            theme: theme,
            scale: scale,
            defaultDirection: defaultDirection,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

class _DocumentPreviewNode extends StatelessWidget {
  const _DocumentPreviewNode({
    required this.node,
    required this.theme,
    required this.scale,
    required this.defaultDirection,
  });

  final DocumentNode node;
  final DocumentThemeDefinition theme;
  final double scale;
  final DocumentTextDirection defaultDirection;

  @override
  Widget build(BuildContext context) {
    if (node is DocumentParagraph) {
      final paragraph = node as DocumentParagraph;
      return Text(
        paragraph.text,
        textDirection: _flutterDirection(
          paragraph.direction,
          fallback: defaultDirection,
        ),
        style: _documentTextStyle(
          theme: theme,
          size: theme.typography.bodySize * scale,
          weight: paragraph.weight,
          color: _documentColor(theme.colors.textSecondary),
        ),
      );
    }
    if (node is DocumentHeading) {
      final heading = node as DocumentHeading;
      final size = switch (heading.level) {
        1 => theme.typography.titleSize,
        2 => theme.typography.sectionSize,
        3 => theme.typography.bodySize,
        4 => theme.typography.labelSize,
        5 => theme.typography.captionSize,
        _ => theme.typography.captionSize,
      };
      return Padding(
        padding: EdgeInsets.only(
          top: theme.spacing.elementGap * scale,
          bottom: theme.spacing.elementGap * scale,
        ),
        child: Text(
          heading.text,
          textDirection: _flutterDirection(
            heading.direction,
            fallback: defaultDirection,
          ),
          style: _documentTextStyle(
            theme: theme,
            size: size * scale,
            weight: heading.weight,
            color: _documentColor(theme.colors.textPrimary),
          ),
        ),
      );
    }
    if (node is DocumentMetric) {
      return _DocumentMetricCard(
        metric: node as DocumentMetric,
        theme: theme,
        scale: scale,
      );
    }
    if (node is DocumentMetricGrid) {
      return _DocumentMetricGrid(
        grid: node as DocumentMetricGrid,
        theme: theme,
        scale: scale,
      );
    }
    if (node is DocumentTable) {
      return _DocumentTableView(
        table: node as DocumentTable,
        theme: theme,
        scale: scale,
        defaultDirection: defaultDirection,
      );
    }
    if (node is DocumentChart) {
      return _DocumentChartView(
        chart: node as DocumentChart,
        theme: theme,
        scale: scale,
      );
    }
    if (node is DocumentImage) {
      final image = node as DocumentImage;
      return _DocumentImageView(image: image, scale: scale, theme: theme);
    }
    if (node is DocumentQrCode) {
      return _DocumentQrCodeView(
        code: node as DocumentQrCode,
        theme: theme,
        scale: scale,
      );
    }
    if (node is DocumentSignatureArea) {
      return _DocumentSignatureView(
        signature: node as DocumentSignatureArea,
        theme: theme,
        scale: scale,
      );
    }
    if (node is DocumentInfoGrid) {
      return _DocumentInfoGridView(
        grid: node as DocumentInfoGrid,
        theme: theme,
        scale: scale,
        defaultDirection: defaultDirection,
      );
    }
    if (node is DocumentStatusBanner) {
      return _DocumentStatusView(
        banner: node as DocumentStatusBanner,
        theme: theme,
        scale: scale,
      );
    }
    if (node is DocumentFinancialSummary) {
      return _DocumentFinancialSummaryView(
        summary: node as DocumentFinancialSummary,
        theme: theme,
        scale: scale,
        defaultDirection: defaultDirection,
      );
    }
    if (node is DocumentCallout) {
      return _DocumentCalloutView(
        callout: node as DocumentCallout,
        theme: theme,
        scale: scale,
      );
    }
    if (node is DocumentDivider) {
      final divider = node as DocumentDivider;
      return Padding(
        padding: EdgeInsets.symmetric(
          vertical: (divider.spacing ?? theme.spacing.blockGap) * scale,
        ),
        child: Container(
          height: (divider.thickness ?? theme.tables.borderWidth) * scale,
          color: _documentColor(divider.color ?? theme.colors.border),
        ),
      );
    }
    if (node is DocumentPageBreak) {
      return Padding(
        padding: EdgeInsets.symmetric(
          vertical: theme.spacing.sectionGap * scale,
        ),
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: theme.tables.borderWidth * scale,
                color: _documentColor(theme.colors.border),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: theme.spacing.elementGap * scale,
              ),
              child: Text(
                defaultDirection == DocumentTextDirection.rightToLeft
                    ? 'فاصل صفحة'
                    : 'Page break',
                style: _documentTextStyle(
                  theme: theme,
                  size: theme.typography.captionSize * scale,
                  weight: theme.typography.labelWeight,
                  color: _documentColor(theme.colors.textMuted),
                ),
              ),
            ),
            Expanded(
              child: Container(
                height: theme.tables.borderWidth * scale,
                color: _documentColor(theme.colors.border),
              ),
            ),
          ],
        ),
      );
    }

    throw UnsupportedError(
      'Flutter document preview does not support node type ${node.runtimeType}.',
    );
  }
}

class _DocumentMetricGrid extends StatelessWidget {
  const _DocumentMetricGrid({
    required this.grid,
    required this.theme,
    required this.scale,
  });

  final DocumentMetricGrid grid;
  final DocumentThemeDefinition theme;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final gap = theme.spacing.blockGap * scale;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth - gap * (grid.columns - 1)) / grid.columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final metric in grid.metrics)
              SizedBox(
                width: width,
                child: _DocumentMetricCard(
                  metric: metric,
                  theme: theme,
                  scale: scale,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DocumentMetricCard extends StatelessWidget {
  const _DocumentMetricCard({
    required this.metric,
    required this.theme,
    required this.scale,
  });

  final DocumentMetric metric;
  final DocumentThemeDefinition theme;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final spacing = theme.spacing;
    final colors = theme.colors;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _documentColor(colors.surface),
        border: Border.all(
          color: _documentColor(colors.border),
          width: theme.tables.borderWidth * scale,
        ),
        borderRadius: BorderRadius.circular(theme.radius.card * scale),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: theme.metrics.accentBarHeight * scale,
            color: _documentColor(colors.primary),
          ),
          Padding(
            padding: EdgeInsets.all(spacing.cardPadding * scale),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metric.label,
                  style: _documentTextStyle(
                    theme: theme,
                    size: theme.metrics.labelSize * scale,
                    weight: theme.typography.labelWeight,
                    color: _documentColor(colors.textMuted),
                  ),
                ),
                SizedBox(height: theme.metrics.labelValueGap * scale),
                Text(
                  _documentValueText(metric.value),
                  style: _documentTextStyle(
                    theme: theme,
                    size: theme.metrics.valueSize * scale,
                    weight: theme.typography.metricWeight,
                    color: _documentColor(colors.textPrimary),
                  ),
                ),
                if (metric.caption != null) ...[
                  SizedBox(height: spacing.elementGap * scale),
                  Text(
                    metric.caption!,
                    style: _documentTextStyle(
                      theme: theme,
                      size: theme.metrics.captionSize * scale,
                      weight: theme.typography.bodyWeight,
                      color: _documentColor(colors.textMuted),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentTableView extends StatelessWidget {
  const _DocumentTableView({
    required this.table,
    required this.theme,
    required this.scale,
    required this.defaultDirection,
  });

  final DocumentTable table;
  final DocumentThemeDefinition theme;
  final double scale;
  final DocumentTextDirection defaultDirection;

  @override
  Widget build(BuildContext context) {
    final style = table.style;
    final tableTokens = theme.tables;
    final striped = style.stripedRows ?? tableTokens.stripedRows;
    final headerColor = _documentColor(
      style.headerColor ?? tableTokens.headerBackground,
    );
    final alternateColor = _documentColor(
      style.alternateRowColor ?? tableTokens.alternateRowBackground,
    );
    final compact = style.compact ?? tableTokens.compactRows;
    final showBorders = style.showBorders ?? tableTokens.showBorders;
    final horizontalPadding =
        tableTokens.horizontalPadding * scale * (compact ? 0.8 : 1);
    final verticalPadding =
        tableTokens.verticalPadding * scale * (compact ? 0.8 : 1);
    final columnWidths = <int, TableColumnWidth>{
      for (var index = 0; index < table.columns.length; index++)
        index: style.columnWeights == null
            ? const FlexColumnWidth(1)
            : FlexColumnWidth(style.columnWeights![index]),
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: MediaQuery.sizeOf(context).width * 0.65,
        ),
        child: Table(
          columnWidths: columnWidths,
          border: showBorders
              ? TableBorder(
                  horizontalInside: BorderSide(
                    color: _documentColor(tableTokens.border),
                    width: tableTokens.borderWidth * scale,
                  ),
                  bottom: BorderSide(
                    color: _documentColor(tableTokens.border),
                    width: tableTokens.borderWidth * scale,
                  ),
                )
              : null,
          children: [
            TableRow(
              decoration: BoxDecoration(color: headerColor),
              children: [
                for (final column in table.columns)
                  _DocumentTableCellView(
                    text: column.label,
                    isHeader: true,
                    alignment: column.alignment,
                    defaultDirection: defaultDirection,
                    horizontalPadding: horizontalPadding,
                    verticalPadding: verticalPadding,
                    theme: theme,
                    scale: scale,
                  ),
              ],
            ),
            for (var rowIndex = 0; rowIndex < table.rows.length; rowIndex++)
              TableRow(
                decoration: BoxDecoration(
                  color: striped && rowIndex.isOdd
                      ? alternateColor
                      : _documentColor(theme.colors.surface),
                ),
                children: [
                  for (
                    var columnIndex = 0;
                    columnIndex < table.columns.length;
                    columnIndex++
                  )
                    _DocumentTableCellView(
                      text: _documentValueText(
                        table.rows[rowIndex].cells[columnIndex].value,
                      ),
                      isHeader: false,
                      alignment: table.columns[columnIndex].alignment,
                      direction:
                          table.rows[rowIndex].cells[columnIndex].direction,
                      defaultDirection: defaultDirection,
                      horizontalPadding: horizontalPadding,
                      verticalPadding: verticalPadding,
                      theme: theme,
                      scale: scale,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _DocumentTableCellView extends StatelessWidget {
  const _DocumentTableCellView({
    required this.text,
    required this.isHeader,
    required this.alignment,
    required this.defaultDirection,
    required this.horizontalPadding,
    required this.verticalPadding,
    required this.theme,
    required this.scale,
    this.direction,
  });

  final String text;
  final bool isHeader;
  final DocumentCellAlignment alignment;
  final DocumentTextDirection? direction;
  final DocumentTextDirection defaultDirection;
  final double horizontalPadding;
  final double verticalPadding;
  final DocumentThemeDefinition theme;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final textAlign = switch (alignment) {
      DocumentCellAlignment.leading => TextAlign.start,
      DocumentCellAlignment.center => TextAlign.center,
      DocumentCellAlignment.trailing ||
      DocumentCellAlignment.decimal => TextAlign.end,
    };
    final isHeader = this.isHeader;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: Text(
        text,
        textAlign: textAlign,
        textDirection: _flutterDirection(
          direction ?? DocumentTextDirection.auto,
          fallback: defaultDirection,
        ),
        style: _documentTextStyle(
          theme: theme,
          size:
              (isHeader
                  ? theme.typography.tableHeaderSize
                  : theme.typography.tableCellSize) *
              scale,
          weight: isHeader
              ? theme.typography.tableHeaderWeight
              : theme.typography.tableCellWeight,
          color: _documentColor(
            isHeader ? theme.tables.headerText : theme.tables.cellText,
          ),
        ),
      ),
    );
  }
}

class _DocumentChartView extends StatelessWidget {
  const _DocumentChartView({
    required this.chart,
    required this.theme,
    required this.scale,
  });

  final DocumentChart chart;
  final DocumentThemeDefinition theme;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final charts = theme.charts;
    final colors = charts.palette.map(_documentColor).toList(growable: false);
    final legendItems =
        chart.type == DocumentChartType.pie ||
            chart.type == DocumentChartType.donut
        ? chart.series.single.points
              .asMap()
              .entries
              .map(
                (entry) => _ChartLegendItem(
                  label: entry.value.label,
                  color: colors[entry.key % colors.length],
                ),
              )
              .toList(growable: false)
        : chart.series
              .asMap()
              .entries
              .map(
                (entry) => _ChartLegendItem(
                  label: entry.value.label,
                  color: entry.value.color == null
                      ? colors[entry.key % colors.length]
                      : _documentColor(entry.value.color!),
                ),
              )
              .toList(growable: false);

    return Container(
      padding: EdgeInsets.all(theme.spacing.chartPadding * scale),
      decoration: BoxDecoration(
        color: _documentColor(charts.background),
        border: Border.all(
          color: _documentColor(theme.colors.border),
          width: theme.tables.borderWidth * scale,
        ),
        borderRadius: BorderRadius.circular(theme.radius.card * scale),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            chart.title,
            style: _documentTextStyle(
              theme: theme,
              size: theme.typography.sectionSize * scale,
              weight: theme.typography.sectionWeight,
              color: _documentColor(theme.colors.textPrimary),
            ),
          ),
          if (chart.subtitle != null) ...[
            SizedBox(height: theme.spacing.elementGap * scale),
            Text(
              chart.subtitle!,
              style: _documentTextStyle(
                theme: theme,
                size: theme.typography.captionSize * scale,
                weight: theme.typography.bodyWeight,
                color: _documentColor(theme.colors.textMuted),
              ),
            ),
          ],
          SizedBox(height: theme.spacing.blockGap * scale),
          SizedBox(
            height: charts.height * scale,
            width: double.infinity,
            child: CustomPaint(
              painter: _DocumentChartPainter(chart: chart, theme: theme),
            ),
          ),
          if (chart.showLegend) ...[
            SizedBox(height: theme.spacing.blockGap * scale),
            Wrap(
              spacing: charts.legendGap * scale,
              runSpacing: theme.spacing.elementGap * scale,
              children: [
                for (final item in legendItems)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: theme.typography.captionSize * scale,
                        height: theme.typography.captionSize * scale,
                        decoration: BoxDecoration(
                          color: item.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: theme.spacing.elementGap * scale),
                      Text(
                        item.label,
                        style: _documentTextStyle(
                          theme: theme,
                          size: theme.typography.captionSize * scale,
                          weight: theme.typography.labelWeight,
                          color: _documentColor(theme.colors.textSecondary),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ChartLegendItem {
  const _ChartLegendItem({required this.label, required this.color});

  final String label;
  final Color color;
}

class _DocumentChartPainter extends CustomPainter {
  const _DocumentChartPainter({required this.chart, required this.theme});

  final DocumentChart chart;
  final DocumentThemeDefinition theme;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    switch (chart.type) {
      case DocumentChartType.pie:
      case DocumentChartType.donut:
        _paintCircular(canvas, size);
        break;
      case DocumentChartType.bar:
        _paintBars(canvas, size);
        break;
      case DocumentChartType.line:
        _paintLines(canvas, size);
        break;
    }
  }

  void _paintCircular(Canvas canvas, Size size) {
    final points = chart.series.single.points;
    final total = points.fold<double>(0, (sum, point) => sum + point.value);
    if (total <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.43;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final palette = theme.charts.palette;
    var startAngle = -math.pi / 2;

    for (var index = 0; index < points.length; index++) {
      final sweep = points[index].value / total * math.pi * 2;
      final color = _documentColor(palette[index % palette.length]);
      final paint = Paint()
        ..color = color
        ..style = chart.type == DocumentChartType.donut
            ? PaintingStyle.stroke
            : PaintingStyle.fill
        ..strokeWidth = radius * (1 - theme.charts.donutHoleRatio)
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        chart.type == DocumentChartType.donut
            ? Rect.fromCircle(
                center: center,
                radius: radius * (1 + theme.charts.donutHoleRatio) / 2,
              )
            : rect,
        startAngle,
        sweep,
        chart.type == DocumentChartType.pie,
        paint,
      );
      startAngle += sweep;
    }
  }

  void _paintBars(Canvas canvas, Size size) {
    final values = chart.series
        .expand((series) => series.points.map((point) => point.value))
        .toList(growable: false);
    var minValue = math
        .min(0.0, values.reduce((a, b) => math.min(a, b).toDouble()))
        .toDouble();
    var maxValue = math
        .max(0.0, values.reduce((a, b) => math.max(a, b).toDouble()))
        .toDouble();
    if (minValue == maxValue) maxValue = minValue + 1;
    final top = size.height * 0.08;
    final bottom = size.height * 0.82;
    final plotHeight = bottom - top;
    final left = size.width * 0.035;
    final plotWidth = size.width - left * 2;
    final baseline = top + (maxValue / (maxValue - minValue)) * plotHeight;
    _paintGrid(canvas, size, left, top, plotWidth, plotHeight);
    final pointCount = chart.series.first.points.length;
    final groupWidth = plotWidth / pointCount;
    final barWidth = groupWidth / (chart.series.length + 1.4);

    for (
      var seriesIndex = 0;
      seriesIndex < chart.series.length;
      seriesIndex++
    ) {
      final series = chart.series[seriesIndex];
      final color = _seriesColor(seriesIndex, series.color);
      final paint = Paint()..color = color;
      for (
        var pointIndex = 0;
        pointIndex < series.points.length;
        pointIndex++
      ) {
        final value = series.points[pointIndex].value;
        final y = top + (maxValue - value) / (maxValue - minValue) * plotHeight;
        final x =
            left +
            groupWidth * pointIndex +
            groupWidth / 2 +
            (seriesIndex - (chart.series.length - 1) / 2) * barWidth -
            barWidth / 2;
        final barRect = Rect.fromLTRB(
          x,
          math.min(y, baseline).toDouble(),
          x + barWidth * 0.82,
          math.max(y, baseline).toDouble(),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            barRect,
            Radius.circular(theme.charts.barRadius),
          ),
          paint,
        );
      }
    }
  }

  void _paintLines(Canvas canvas, Size size) {
    final values = chart.series
        .expand((series) => series.points.map((point) => point.value))
        .toList(growable: false);
    var minValue = values.reduce((a, b) => math.min(a, b).toDouble());
    var maxValue = values.reduce((a, b) => math.max(a, b).toDouble());
    if (minValue == maxValue) {
      minValue -= 1;
      maxValue += 1;
    }
    final top = size.height * 0.08;
    final bottom = size.height * 0.82;
    final plotHeight = bottom - top;
    final left = size.width * 0.035;
    final plotWidth = size.width - left * 2;
    _paintGrid(canvas, size, left, top, plotWidth, plotHeight);

    for (
      var seriesIndex = 0;
      seriesIndex < chart.series.length;
      seriesIndex++
    ) {
      final series = chart.series[seriesIndex];
      final path = Path();
      final color = _seriesColor(seriesIndex, series.color);
      for (
        var pointIndex = 0;
        pointIndex < series.points.length;
        pointIndex++
      ) {
        final x =
            left +
            (series.points.length == 1
                ? plotWidth / 2
                : plotWidth * pointIndex / (series.points.length - 1));
        final y =
            top +
            (maxValue - series.points[pointIndex].value) /
                (maxValue - minValue) *
                plotHeight;
        final point = Offset(x, y);
        if (pointIndex == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
        canvas.drawCircle(
          point,
          theme.charts.pointRadius,
          Paint()..color = color,
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = theme.charts.lineWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  void _paintGrid(
    Canvas canvas,
    Size size,
    double left,
    double top,
    double width,
    double height,
  ) {
    if (!chart.showGrid) return;
    final paint = Paint()
      ..color = _documentColor(theme.charts.grid)
      ..strokeWidth = theme.charts.lineWidth * 0.55;
    for (var row = 0; row <= 4; row++) {
      final y = top + height * row / 4;
      canvas.drawLine(Offset(left, y), Offset(left + width, y), paint);
    }
  }

  Color _seriesColor(int index, String? explicitColor) => explicitColor == null
      ? _documentColor(
          theme.charts.palette[index % theme.charts.palette.length],
        )
      : _documentColor(explicitColor);

  @override
  bool shouldRepaint(covariant _DocumentChartPainter oldDelegate) =>
      !identical(oldDelegate.chart, chart) ||
      !identical(oldDelegate.theme, theme);
}

class _DocumentImageView extends StatelessWidget {
  const _DocumentImageView({
    required this.image,
    required this.scale,
    required this.theme,
  });

  final DocumentImage image;
  final double scale;
  final DocumentThemeDefinition theme;

  @override
  Widget build(BuildContext context) {
    final alignment = switch (image.alignment) {
      DocumentImageAlignment.leading => AlignmentDirectional.centerStart,
      DocumentImageAlignment.center => Alignment.center,
      DocumentImageAlignment.trailing => AlignmentDirectional.centerEnd,
    };
    final fit = switch (image.fit) {
      DocumentImageFit.contain => BoxFit.contain,
      DocumentImageFit.cover => BoxFit.cover,
      DocumentImageFit.fill => BoxFit.fill,
    };
    return Align(
      alignment: alignment,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.memory(
            image.bytes,
            width: image.widthPoints == null
                ? null
                : image.widthPoints! * scale,
            height: image.heightPoints == null
                ? null
                : image.heightPoints! * scale,
            fit: fit,
            errorBuilder: (_, _, _) => Text(
              'Image could not be decoded',
              style: _documentTextStyle(
                theme: theme,
                size: theme.typography.captionSize * scale,
                weight: theme.typography.bodyWeight,
                color: _documentColor(theme.colors.danger),
              ),
            ),
          ),
          if (image.caption != null)
            Padding(
              padding: EdgeInsets.only(top: theme.spacing.elementGap * scale),
              child: Text(
                image.caption!,
                textAlign: TextAlign.center,
                style: _documentTextStyle(
                  theme: theme,
                  size: theme.typography.captionSize * scale,
                  weight: theme.typography.bodyWeight,
                  color: _documentColor(theme.colors.textMuted),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DocumentQrCodeView extends StatelessWidget {
  const _DocumentQrCodeView({
    required this.code,
    required this.theme,
    required this.scale,
  });

  final DocumentQrCode code;
  final DocumentThemeDefinition theme;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final size = code.sizePoints * scale;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: PrettyQrView.data(
              data: code.payload,
              decoration: PrettyQrDecoration(
                shape: PrettyQrSmoothSymbol(
                  color: _documentColor(theme.colors.textPrimary),
                ),
              ),
            ),
          ),
          if (code.caption != null)
            Padding(
              padding: EdgeInsets.only(top: theme.spacing.elementGap * scale),
              child: Text(
                code.caption!,
                style: _documentTextStyle(
                  theme: theme,
                  size: theme.typography.captionSize * scale,
                  weight: theme.typography.bodyWeight,
                  color: _documentColor(theme.colors.textMuted),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DocumentSignatureView extends StatelessWidget {
  const _DocumentSignatureView({
    required this.signature,
    required this.theme,
    required this.scale,
  });

  final DocumentSignatureArea signature;
  final DocumentThemeDefinition theme;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final spacing = theme.spacing;
    final colors = theme.colors;
    return Container(
      padding: EdgeInsets.all(spacing.cardPadding * scale),
      decoration: BoxDecoration(
        border: Border.all(
          color: _documentColor(colors.border),
          width: theme.tables.borderWidth * scale,
        ),
        borderRadius: BorderRadius.circular(theme.radius.card * scale),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            signature.label,
            style: _documentTextStyle(
              theme: theme,
              size: theme.typography.labelSize * scale,
              weight: theme.typography.sectionWeight,
              color: _documentColor(colors.textPrimary),
            ),
          ),
          SizedBox(height: spacing.sectionGap * scale),
          if (signature.visualSignatureBytes case final bytes?)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Image.memory(
                bytes,
                height: 54 * scale,
                fit: BoxFit.contain,
              ),
            )
          else
            Container(
              height: 48 * scale,
              width: 180 * scale,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: _documentColor(colors.border),
                    width: theme.tables.borderWidth * scale,
                  ),
                ),
              ),
            ),
          SizedBox(height: spacing.elementGap * scale),
          if (signature.signerName != null)
            Text(
              signature.signerName!,
              style: _documentTextStyle(
                theme: theme,
                size: theme.typography.bodySize * scale,
                weight: theme.typography.sectionWeight,
                color: _documentColor(colors.textPrimary),
              ),
            ),
          if (signature.roleLabel != null)
            Text(
              signature.roleLabel!,
              style: _documentTextStyle(
                theme: theme,
                size: theme.typography.captionSize * scale,
                weight: theme.typography.bodyWeight,
                color: _documentColor(colors.textMuted),
              ),
            ),
          if (signature.approvalReference != null)
            Text(
              signature.approvalReference!,
              style: _documentTextStyle(
                theme: theme,
                size: theme.typography.captionSize * scale,
                weight: theme.typography.bodyWeight,
                color: _documentColor(colors.textMuted),
              ),
            ),
          if (signature.approvedAt != null)
            Text(
              signature.approvedAt!.toIso8601String(),
              style: _documentTextStyle(
                theme: theme,
                size: theme.typography.captionSize * scale,
                weight: theme.typography.bodyWeight,
                color: _documentColor(colors.textMuted),
              ),
            ),
        ],
      ),
    );
  }
}

class _DocumentInfoGridView extends StatelessWidget {
  const _DocumentInfoGridView({
    required this.grid,
    required this.theme,
    required this.scale,
    required this.defaultDirection,
  });

  final DocumentInfoGrid grid;
  final DocumentThemeDefinition theme;
  final double scale;
  final DocumentTextDirection defaultDirection;

  @override
  Widget build(BuildContext context) {
    final gap = theme.spacing.elementGap * scale;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth - gap * (grid.columns - 1)) / grid.columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final item in grid.items)
              Container(
                width: width,
                padding: EdgeInsets.all(
                  (grid.compact
                          ? theme.spacing.compactCardPadding
                          : theme.spacing.cardPadding) *
                      scale,
                ),
                decoration: BoxDecoration(
                  color: _documentColor(theme.colors.surfaceSubtle),
                  border: Border.all(
                    color: _documentColor(theme.colors.border),
                    width: theme.tables.borderWidth * scale,
                  ),
                  borderRadius: BorderRadius.circular(
                    theme.radius.card * scale,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: _documentTextStyle(
                        theme: theme,
                        size: theme.typography.labelSize * scale,
                        weight: theme.typography.labelWeight,
                        color: _documentColor(theme.colors.textMuted),
                      ),
                    ),
                    SizedBox(height: gap),
                    Text(
                      _documentValueText(item.value),
                      textDirection: _flutterDirection(
                        item.direction,
                        fallback: defaultDirection,
                      ),
                      style: _documentTextStyle(
                        theme: theme,
                        size: theme.typography.bodySize * scale,
                        weight: theme.typography.sectionWeight,
                        color: _documentColor(theme.colors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DocumentStatusView extends StatelessWidget {
  const _DocumentStatusView({
    required this.banner,
    required this.theme,
    required this.scale,
  });

  final DocumentStatusBanner banner;
  final DocumentThemeDefinition theme;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final tone = _documentToneColor(banner.tone, theme);
    return Container(
      padding: EdgeInsets.all(theme.spacing.cardPadding * scale),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.08),
        border: Border.all(
          color: tone,
          width: theme.tables.borderWidth * scale,
        ),
        borderRadius: BorderRadius.circular(theme.radius.callout * scale),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: theme.metrics.accentBarHeight * scale,
            height: 36 * scale,
            margin: EdgeInsetsDirectional.only(
              end: theme.spacing.elementGap * scale,
            ),
            decoration: BoxDecoration(
              color: tone,
              borderRadius: BorderRadius.circular(theme.radius.badge * scale),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  banner.label,
                  style: _documentTextStyle(
                    theme: theme,
                    size: theme.typography.bodySize * scale,
                    weight: theme.typography.sectionWeight,
                    color: _documentColor(theme.colors.textPrimary),
                  ),
                ),
                if (banner.detail != null) ...[
                  SizedBox(height: theme.spacing.elementGap * scale),
                  Text(
                    banner.detail!,
                    style: _documentTextStyle(
                      theme: theme,
                      size: theme.typography.captionSize * scale,
                      weight: theme.typography.bodyWeight,
                      color: _documentColor(theme.colors.textSecondary),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentFinancialSummaryView extends StatelessWidget {
  const _DocumentFinancialSummaryView({
    required this.summary,
    required this.theme,
    required this.scale,
    required this.defaultDirection,
  });

  final DocumentFinancialSummary summary;
  final DocumentThemeDefinition theme;
  final double scale;
  final DocumentTextDirection defaultDirection;

  @override
  Widget build(BuildContext context) {
    final spacing = theme.spacing;
    final colors = theme.colors;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _documentColor(colors.surface),
        border: Border.all(
          color: _documentColor(colors.border),
          width: theme.tables.borderWidth * scale,
        ),
        borderRadius: BorderRadius.circular(theme.radius.card * scale),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: theme.metrics.accentBarHeight * scale,
            color: _documentColor(colors.primary),
          ),
          if (summary.title != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                spacing.cardPadding * scale,
                spacing.elementGap * scale,
                spacing.cardPadding * scale,
                spacing.elementGap * scale,
              ),
              child: Text(
                summary.title!,
                style: _documentTextStyle(
                  theme: theme,
                  size: theme.typography.sectionSize * scale,
                  weight: theme.typography.sectionWeight,
                  color: _documentColor(colors.primary),
                ),
              ),
            ),
          for (final line in summary.lines)
            _DocumentFinancialLineView(
              line: line,
              theme: theme,
              scale: scale,
              defaultDirection: defaultDirection,
            ),
          SizedBox(height: spacing.elementGap * scale),
        ],
      ),
    );
  }
}

class _DocumentFinancialLineView extends StatelessWidget {
  const _DocumentFinancialLineView({
    required this.line,
    required this.theme,
    required this.scale,
    required this.defaultDirection,
  });

  final DocumentFinancialLine line;
  final DocumentThemeDefinition theme;
  final double scale;
  final DocumentTextDirection defaultDirection;

  @override
  Widget build(BuildContext context) {
    final isTotal = line.emphasis == DocumentFinancialEmphasis.total;
    final isOutstanding =
        line.emphasis == DocumentFinancialEmphasis.outstanding;
    final isSecondary = line.emphasis == DocumentFinancialEmphasis.secondary;
    final colors = theme.colors;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.cardPadding * scale,
        vertical: theme.spacing.elementGap * scale,
      ),
      decoration: isTotal
          ? BoxDecoration(
              color: _documentColor(colors.surfaceSubtle),
              border: Border(
                top: BorderSide(
                  color: _documentColor(colors.primary),
                  width: theme.tables.borderWidth * 2 * scale,
                ),
                bottom: BorderSide(
                  color: _documentColor(colors.border),
                  width: theme.tables.borderWidth * scale,
                ),
              ),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.label,
                  style: _documentTextStyle(
                    theme: theme,
                    size:
                        (isTotal
                            ? theme.typography.sectionSize
                            : theme.typography.bodySize) *
                        scale,
                    weight: isTotal
                        ? theme.typography.sectionWeight
                        : theme.typography.bodyWeight,
                    color: _documentColor(
                      isSecondary ? colors.textMuted : colors.textPrimary,
                    ),
                  ),
                ),
                if (line.note != null) ...[
                  SizedBox(height: theme.spacing.elementGap * 0.5 * scale),
                  Text(
                    line.note!,
                    style: _documentTextStyle(
                      theme: theme,
                      size: theme.typography.captionSize * scale,
                      weight: theme.typography.bodyWeight,
                      color: _documentColor(colors.textMuted),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: theme.spacing.blockGap * scale),
          Text(
            _documentValueText(line.value),
            textAlign: TextAlign.end,
            textDirection: _flutterDirection(
              DocumentTextDirection.auto,
              fallback: defaultDirection,
            ),
            style: _documentTextStyle(
              theme: theme,
              size:
                  (isTotal
                      ? theme.typography.metricValueSize
                      : theme.typography.bodySize) *
                  scale,
              weight: isTotal || isOutstanding
                  ? theme.typography.metricWeight
                  : theme.typography.bodyWeight,
              color: _documentColor(
                isOutstanding ? colors.danger : colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentCalloutView extends StatelessWidget {
  const _DocumentCalloutView({
    required this.callout,
    required this.theme,
    required this.scale,
  });

  final DocumentCallout callout;
  final DocumentThemeDefinition theme;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final tone = _documentToneColor(callout.tone, theme);
    final colors = theme.colors;
    return Container(
      padding: EdgeInsets.all(theme.spacing.cardPadding * scale),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.08),
        border: Border.all(
          color: tone,
          width: theme.metrics.accentBarHeight * scale,
        ),
        borderRadius: BorderRadius.circular(theme.radius.callout * scale),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            callout.title,
            style: _documentTextStyle(
              theme: theme,
              size: theme.typography.bodySize * scale,
              weight: theme.typography.sectionWeight,
              color: _documentColor(colors.textPrimary),
            ),
          ),
          SizedBox(height: theme.spacing.elementGap * scale),
          Text(
            callout.body,
            style: _documentTextStyle(
              theme: theme,
              size: theme.typography.bodySize * scale,
              weight: theme.typography.bodyWeight,
              color: _documentColor(colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

Color _documentToneColor(
  DocumentStatusTone tone,
  DocumentThemeDefinition theme,
) {
  final colors = theme.colors;
  return _documentColor(switch (tone) {
    DocumentStatusTone.neutral => colors.textMuted,
    DocumentStatusTone.info => colors.info,
    DocumentStatusTone.success => colors.success,
    DocumentStatusTone.warning => colors.warning,
    DocumentStatusTone.danger => colors.danger,
  });
}

Color _documentColor(String hex) {
  final normalized = hex.replaceFirst('#', '');
  if (!RegExp(r'^[0-9A-Fa-f]{6}$').hasMatch(normalized)) {
    throw ArgumentError.value(hex, 'hex', 'Expected a six-digit RGB color.');
  }
  return Color(0xFF000000 | int.parse(normalized, radix: 16));
}

TextDirection _flutterDirection(
  DocumentTextDirection direction, {
  DocumentTextDirection fallback = DocumentTextDirection.leftToRight,
}) {
  final resolved = direction == DocumentTextDirection.auto
      ? fallback
      : direction;
  return resolved == DocumentTextDirection.rightToLeft
      ? TextDirection.rtl
      : TextDirection.ltr;
}

String _documentValueText(DocumentValue value) => switch (value) {
  DocumentTextValue() => (value as DocumentTextValue).value,
  DocumentIntegerValue() => (value as DocumentIntegerValue).value.toString(),
  DocumentDecimalValue() => (value as DocumentDecimalValue).value,
  DocumentDateTimeValue() =>
    (value as DocumentDateTimeValue).value.toIso8601String(),
  DocumentBooleanValue() =>
    (value as DocumentBooleanValue).value ? 'True' : 'False',
};

TextStyle _documentTextStyle({
  required DocumentThemeDefinition theme,
  required double size,
  required DocumentTextWeight weight,
  required Color color,
}) {
  final fontWeight = switch (weight) {
    DocumentTextWeight.thin => FontWeight.w100,
    DocumentTextWeight.extraLight => FontWeight.w200,
    DocumentTextWeight.light => FontWeight.w300,
    DocumentTextWeight.regular => FontWeight.w400,
    DocumentTextWeight.medium => FontWeight.w500,
    DocumentTextWeight.semiBold => FontWeight.w600,
    DocumentTextWeight.bold => FontWeight.w700,
  };
  return TextStyle(
    fontFamily: theme.typography.fontFamily,
    fontSize: size,
    height: theme.typography.lineHeight,
    fontWeight: fontWeight,
    color: color,
  );
}
