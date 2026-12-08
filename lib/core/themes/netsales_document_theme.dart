import 'package:document_engine/document_engine.dart';
import 'package:flutter/material.dart';
import 'package:netsales/core/themes/app_colors.dart';

/// NetSales-owned executive document design preset.
///
/// PDF output intentionally uses the light semantic palette for print
/// consistency. All brand, semantic, surface, and chart colors are projected
/// from AppColors at this application boundary; document_engine remains
/// renderer-neutral and independent from Flutter.
abstract final class NetSalesDocumentThemes {
  static final AppColors _printColors = AppColors.lightColors;

  static String _hex(Color color) => AppColors.toArgbHex(color).substring(4);

  static final DocumentThemeDefinition executiveEditorial =
      DocumentThemeDefinition(
        id: 'netsales.document.executive-editorial',
        version: '1.0.0',
        colors: DocumentColorTokens(
          primary: _hex(_printColors.primary),
          primaryDeep: _hex(_printColors.onPrimaryContainer),
          secondary: _hex(_printColors.secondary),
          accent: _hex(_printColors.executiveGoldAccent),
          canvas: _hex(_printColors.background),
          surface: _hex(_printColors.surface),
          surfaceSubtle: _hex(_printColors.surfaceContainerLow),
          textPrimary: _hex(_printColors.onSurface),
          textSecondary: _hex(_printColors.onSurfaceVariant),
          textMuted: _hex(_printColors.outline),
          border: _hex(_printColors.outlineVariant),
          borderSubtle: _hex(_printColors.surfaceContainerHigh),
          success: _hex(_printColors.success),
          warning: _hex(_printColors.warning),
          danger: _hex(_printColors.error),
          info: _hex(_printColors.info),
          white: _hex(_printColors.surfaceBright),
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
          palette: [
            _hex(_printColors.primary),
            _hex(_printColors.secondary),
            _hex(_printColors.executiveGoldAccent),
            _hex(_printColors.info),
            _hex(_printColors.purpleAccent),
            _hex(_printColors.roseAccent),
          ],
          background: _hex(_printColors.surface),
          grid: _hex(_printColors.outlineVariant),
          axisText: _hex(_printColors.onSurfaceVariant),
          lineWidth: 2,
          pointRadius: 2.8,
          barRadius: 3,
          donutHoleRatio: 0.58,
          legendGap: 8,
          height: 190,
        ),
        tables: DocumentTableTokens(
          headerBackground: _hex(_printColors.secondaryContainer),
          alternateRowBackground: _hex(_printColors.surfaceContainerLow),
          headerText: _hex(_printColors.onSecondaryContainer),
          cellText: _hex(_printColors.onSurface),
          border: _hex(_printColors.outlineVariant),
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
