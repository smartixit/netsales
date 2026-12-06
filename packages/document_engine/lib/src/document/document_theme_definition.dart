import '../document/document_node.dart';

/// Versioned, renderer-neutral visual specification for document templates.
///
/// All dimensions are expressed in document points. Flutter preview scales the
/// same coordinate system to its page width; PDF consumes the values directly.
final class DocumentThemeDefinition {
  DocumentThemeDefinition({
    required this.id,
    required this.version,
    required this.colors,
    required this.typography,
    required this.spacing,
    required this.radius,
    required this.metrics,
    required this.charts,
    required this.tables,
    required this.pageChrome,
  }) {
    if (!RegExp(r'^[a-z][a-z0-9._-]{2,119}$').hasMatch(id)) {
      throw ArgumentError.value(id, 'id', 'Invalid theme identifier.');
    }
    if (!RegExp(r'^\d+\.\d+\.\d+$').hasMatch(version)) {
      throw ArgumentError.value(version, 'version', 'Use semantic versioning.');
    }
  }

  final String id;
  final String version;
  final DocumentColorTokens colors;
  final DocumentTypographyTokens typography;
  final DocumentSpacingTokens spacing;
  final DocumentRadiusTokens radius;
  final DocumentMetricTokens metrics;
  final DocumentChartTokens charts;
  final DocumentTableTokens tables;
  final DocumentPageChromeTokens pageChrome;

  /// Explicitly named NetSales executive visual system, version 1.0.0.
  ///
  /// This is a design preset, not a runtime fallback. A template must select
  /// and store this (or another complete definition) explicitly.
  static final DocumentThemeDefinition executiveEditorial =
      DocumentThemeDefinition(
        id: 'netsales.document.executive-editorial',
        version: '1.0.0',
        colors: DocumentColorTokens(
          primary: '0D7A5F',
          secondary: '159B86',
          accent: 'D6A64F',
          canvas: 'F4F7F6',
          surface: 'FFFFFF',
          surfaceSubtle: 'F7FAF9',
          textPrimary: '172B26',
          textSecondary: '435750',
          textMuted: '71817A',
          border: 'DCE6E1',
          borderSubtle: 'EAF0ED',
          success: '16835D',
          warning: 'B7791F',
          danger: 'C44747',
          info: '3975A8',
          white: 'FFFFFF',
        ),
        typography: DocumentTypographyTokens(
          fontFamily: 'IBM',
          displaySize: 25,
          titleSize: 19,
          sectionSize: 12.5,
          bodySize: 9.5,
          labelSize: 8,
          captionSize: 7.2,
          metricValueSize: 16,
          tableHeaderSize: 8,
          tableCellSize: 8,
          lineHeight: 1.38,
          displayWeight: DocumentTextWeight.bold,
          titleWeight: DocumentTextWeight.bold,
          sectionWeight: DocumentTextWeight.semiBold,
          bodyWeight: DocumentTextWeight.regular,
          labelWeight: DocumentTextWeight.medium,
          metricWeight: DocumentTextWeight.bold,
          tableHeaderWeight: DocumentTextWeight.semiBold,
          tableCellWeight: DocumentTextWeight.regular,
        ),
        spacing: DocumentSpacingTokens(
          pageInset: 34,
          sectionGap: 14,
          blockGap: 9,
          elementGap: 5,
          cardPadding: 10,
          compactCardPadding: 7,
          tableHorizontal: 7,
          tableVertical: 6,
          chartPadding: 10,
          coverInset: 38,
        ),
        radius: DocumentRadiusTokens(
          card: 8,
          section: 6,
          table: 6,
          badge: 20,
          callout: 6,
        ),
        metrics: DocumentMetricTokens(
          accentBarHeight: 3.5,
          iconSize: 13,
          labelSize: 8.2,
          valueSize: 15.5,
          captionSize: 7.2,
          labelValueGap: 6,
          verticalPadding: 8,
        ),
        charts: DocumentChartTokens(
          palette: const [
            '0D7A5F',
            '159B86',
            'D6A64F',
            '3975A8',
            '8A6CB0',
            'C66B55',
          ],
          background: 'FFFFFF',
          grid: 'E6EEEA',
          axisText: '71817A',
          lineWidth: 2,
          pointRadius: 2.8,
          barRadius: 3,
          donutHoleRatio: 0.58,
          legendGap: 8,
          height: 190,
        ),
        tables: DocumentTableTokens(
          headerBackground: 'EAF2EE',
          alternateRowBackground: 'F7FAF9',
          headerText: '203A31',
          cellText: '263B34',
          border: 'DCE6E1',
          headerFontSize: 8,
          cellFontSize: 8,
          horizontalPadding: 7,
          verticalPadding: 6,
          borderWidth: 0.55,
          stripedRows: true,
          showBorders: true,
          compactRows: false,
        ),
        pageChrome: DocumentPageChromeTokens(
          coverTopBandHeight: 8,
          coverBottomBandHeight: 34,
          coverTitleSize: 27,
          coverSubtitleSize: 13,
          coverMetadataKeyWidth: 118,
          runningHeaderLogoSize: 26,
          runningHeaderGap: 9,
          runningHeaderBottomGap: 12,
          footerTopGap: 8,
          footerFontSize: 7,
          pageNumberFontSize: 7,
          coverShowBrandBadge: true,
        ),
      );
}

/// Semantic color palette shared by every renderer.
final class DocumentColorTokens {
  DocumentColorTokens({
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.canvas,
    required this.surface,
    required this.surfaceSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
    required this.borderSubtle,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.white,
  }) {
    for (final entry in <String, String>{
      'primary': primary,
      'secondary': secondary,
      'accent': accent,
      'canvas': canvas,
      'surface': surface,
      'surfaceSubtle': surfaceSubtle,
      'textPrimary': textPrimary,
      'textSecondary': textSecondary,
      'textMuted': textMuted,
      'border': border,
      'borderSubtle': borderSubtle,
      'success': success,
      'warning': warning,
      'danger': danger,
      'info': info,
      'white': white,
    }.entries) {
      _requireHex(entry.value, 'colors.${entry.key}');
    }
  }

  final String primary;
  final String secondary;
  final String accent;
  final String canvas;
  final String surface;
  final String surfaceSubtle;
  final String textPrimary;
  final String textSecondary;
  final String textMuted;
  final String border;
  final String borderSubtle;
  final String success;
  final String warning;
  final String danger;
  final String info;
  final String white;
}

/// Font family and typographic hierarchy. Fonts themselves are host supplied.
final class DocumentTypographyTokens {
  DocumentTypographyTokens({
    required this.fontFamily,
    required this.displaySize,
    required this.titleSize,
    required this.sectionSize,
    required this.bodySize,
    required this.labelSize,
    required this.captionSize,
    required this.metricValueSize,
    required this.tableHeaderSize,
    required this.tableCellSize,
    required this.lineHeight,
    required this.displayWeight,
    required this.titleWeight,
    required this.sectionWeight,
    required this.bodyWeight,
    required this.labelWeight,
    required this.metricWeight,
    required this.tableHeaderWeight,
    required this.tableCellWeight,
  }) {
    if (fontFamily.trim().isEmpty) {
      throw ArgumentError.value(fontFamily, 'fontFamily', 'Must not be empty.');
    }
    _requirePositiveValues(<String, double>{
      'displaySize': displaySize,
      'titleSize': titleSize,
      'sectionSize': sectionSize,
      'bodySize': bodySize,
      'labelSize': labelSize,
      'captionSize': captionSize,
      'metricValueSize': metricValueSize,
      'tableHeaderSize': tableHeaderSize,
      'tableCellSize': tableCellSize,
      'lineHeight': lineHeight,
    });
  }

  final String fontFamily;
  final double displaySize;
  final double titleSize;
  final double sectionSize;
  final double bodySize;
  final double labelSize;
  final double captionSize;
  final double metricValueSize;
  final double tableHeaderSize;
  final double tableCellSize;
  final double lineHeight;
  final DocumentTextWeight displayWeight;
  final DocumentTextWeight titleWeight;
  final DocumentTextWeight sectionWeight;
  final DocumentTextWeight bodyWeight;
  final DocumentTextWeight labelWeight;
  final DocumentTextWeight metricWeight;
  final DocumentTextWeight tableHeaderWeight;
  final DocumentTextWeight tableCellWeight;
}

/// Layout rhythm in document points.
final class DocumentSpacingTokens {
  DocumentSpacingTokens({
    required this.pageInset,
    required this.sectionGap,
    required this.blockGap,
    required this.elementGap,
    required this.cardPadding,
    required this.compactCardPadding,
    required this.tableHorizontal,
    required this.tableVertical,
    required this.chartPadding,
    required this.coverInset,
  }) {
    _requireNonNegativeValues(<String, double>{
      'pageInset': pageInset,
      'sectionGap': sectionGap,
      'blockGap': blockGap,
      'elementGap': elementGap,
      'cardPadding': cardPadding,
      'compactCardPadding': compactCardPadding,
      'tableHorizontal': tableHorizontal,
      'tableVertical': tableVertical,
      'chartPadding': chartPadding,
      'coverInset': coverInset,
    });
  }

  final double pageInset;
  final double sectionGap;
  final double blockGap;
  final double elementGap;
  final double cardPadding;
  final double compactCardPadding;
  final double tableHorizontal;
  final double tableVertical;
  final double chartPadding;
  final double coverInset;
}

/// Corner radii in document points.
final class DocumentRadiusTokens {
  DocumentRadiusTokens({
    required this.card,
    required this.section,
    required this.table,
    required this.badge,
    required this.callout,
  }) {
    _requireNonNegativeValues(<String, double>{
      'card': card,
      'section': section,
      'table': table,
      'badge': badge,
      'callout': callout,
    });
  }

  final double card;
  final double section;
  final double table;
  final double badge;
  final double callout;
}

/// Metric/KPI component geometry and type scale.
final class DocumentMetricTokens {
  DocumentMetricTokens({
    required this.accentBarHeight,
    required this.iconSize,
    required this.labelSize,
    required this.valueSize,
    required this.captionSize,
    required this.labelValueGap,
    required this.verticalPadding,
  }) {
    _requirePositiveValues(<String, double>{
      'accentBarHeight': accentBarHeight,
      'iconSize': iconSize,
      'labelSize': labelSize,
      'valueSize': valueSize,
      'captionSize': captionSize,
      'labelValueGap': labelValueGap,
      'verticalPadding': verticalPadding,
    });
  }

  final double accentBarHeight;
  final double iconSize;
  final double labelSize;
  final double valueSize;
  final double captionSize;
  final double labelValueGap;
  final double verticalPadding;
}

/// Chart palette and geometry. Data and chart type remain in DocumentSnapshot.
final class DocumentChartTokens {
  DocumentChartTokens({
    required Iterable<String> palette,
    required this.background,
    required this.grid,
    required this.axisText,
    required this.lineWidth,
    required this.pointRadius,
    required this.barRadius,
    required this.donutHoleRatio,
    required this.legendGap,
    required this.height,
  }) : palette = List<String>.unmodifiable(palette) {
    if (this.palette.isEmpty) {
      throw ArgumentError('A chart theme must declare a non-empty palette.');
    }
    for (var index = 0; index < this.palette.length; index++) {
      _requireHex(this.palette[index], 'charts.palette[$index]');
    }
    _requireHex(background, 'charts.background');
    _requireHex(grid, 'charts.grid');
    _requireHex(axisText, 'charts.axisText');
    _requirePositiveValues(<String, double>{
      'lineWidth': lineWidth,
      'pointRadius': pointRadius,
      'barRadius': barRadius,
      'legendGap': legendGap,
      'height': height,
    });
    if (!donutHoleRatio.isFinite ||
        donutHoleRatio <= 0 ||
        donutHoleRatio >= 0.9) {
      throw ArgumentError.value(
        donutHoleRatio,
        'donutHoleRatio',
        'Must be between 0 and 0.9.',
      );
    }
  }

  final List<String> palette;
  final String background;
  final String grid;
  final String axisText;
  final double lineWidth;
  final double pointRadius;
  final double barRadius;
  final double donutHoleRatio;
  final double legendGap;
  final double height;
}

/// Table composition defaults. A table node may provide explicit overrides.
final class DocumentTableTokens {
  DocumentTableTokens({
    required this.headerBackground,
    required this.alternateRowBackground,
    required this.headerText,
    required this.cellText,
    required this.border,
    required this.headerFontSize,
    required this.cellFontSize,
    required this.horizontalPadding,
    required this.verticalPadding,
    required this.borderWidth,
    required this.stripedRows,
    required this.showBorders,
    required this.compactRows,
  }) {
    _requireHex(headerBackground, 'tables.headerBackground');
    _requireHex(alternateRowBackground, 'tables.alternateRowBackground');
    _requireHex(headerText, 'tables.headerText');
    _requireHex(cellText, 'tables.cellText');
    _requireHex(border, 'tables.border');
    _requirePositiveValues(<String, double>{
      'headerFontSize': headerFontSize,
      'cellFontSize': cellFontSize,
      'horizontalPadding': horizontalPadding,
      'verticalPadding': verticalPadding,
      'borderWidth': borderWidth,
    });
  }

  final String headerBackground;
  final String alternateRowBackground;
  final String headerText;
  final String cellText;
  final String border;
  final double headerFontSize;
  final double cellFontSize;
  final double horizontalPadding;
  final double verticalPadding;
  final double borderWidth;
  final bool stripedRows;
  final bool showBorders;
  final bool compactRows;
}

/// Shared cover, running header, footer, and page-number geometry.
final class DocumentPageChromeTokens {
  DocumentPageChromeTokens({
    required this.coverTopBandHeight,
    required this.coverBottomBandHeight,
    required this.coverTitleSize,
    required this.coverSubtitleSize,
    required this.coverMetadataKeyWidth,
    required this.runningHeaderLogoSize,
    required this.runningHeaderGap,
    required this.runningHeaderBottomGap,
    required this.footerTopGap,
    required this.footerFontSize,
    required this.pageNumberFontSize,
    required this.coverShowBrandBadge,
  }) {
    _requirePositiveValues(<String, double>{
      'coverTopBandHeight': coverTopBandHeight,
      'coverBottomBandHeight': coverBottomBandHeight,
      'coverTitleSize': coverTitleSize,
      'coverSubtitleSize': coverSubtitleSize,
      'coverMetadataKeyWidth': coverMetadataKeyWidth,
      'runningHeaderLogoSize': runningHeaderLogoSize,
      'runningHeaderGap': runningHeaderGap,
      'runningHeaderBottomGap': runningHeaderBottomGap,
      'footerTopGap': footerTopGap,
      'footerFontSize': footerFontSize,
      'pageNumberFontSize': pageNumberFontSize,
    });
  }

  final double coverTopBandHeight;
  final double coverBottomBandHeight;
  final double coverTitleSize;
  final double coverSubtitleSize;
  final double coverMetadataKeyWidth;
  final double runningHeaderLogoSize;
  final double runningHeaderGap;
  final double runningHeaderBottomGap;
  final double footerTopGap;
  final double footerFontSize;
  final double pageNumberFontSize;
  final bool coverShowBrandBadge;
}

void _requireHex(String value, String name) {
  if (!RegExp(r'^[0-9A-Fa-f]{6}$').hasMatch(value)) {
    throw ArgumentError.value(value, name, 'Use a six-digit RGB hex value.');
  }
}

void _requirePositiveValues(Map<String, double> values) {
  for (final entry in values.entries) {
    if (!entry.value.isFinite || entry.value <= 0) {
      throw ArgumentError.value(
        entry.value,
        entry.key,
        'Must be finite and positive.',
      );
    }
  }
}

void _requireNonNegativeValues(Map<String, double> values) {
  for (final entry in values.entries) {
    if (!entry.value.isFinite || entry.value < 0) {
      throw ArgumentError.value(
        entry.value,
        entry.key,
        'Must be finite and non-negative.',
      );
    }
  }
}
