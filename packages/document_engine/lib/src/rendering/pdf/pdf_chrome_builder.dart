import 'dart:math' as math;

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../document/document_locale.dart';
import '../document_page_profile.dart';
import '../document_render_options.dart';
import 'document_font_weight.dart';
import 'pdf_theme_tokens.dart';

typedef PdfShapedTextFn = pw.Widget Function(
  String text, {
  pw.TextStyle? style,
  pw.TextAlign? textAlign,
  DocumentTextDirection direction,
  DocumentFontWeight fontWeight,
});

/// Builds the executive PDF page chrome: Full-bleed cover page, 3-zone
/// balanced running header, 2-row configurable document colophon footer, and straight
/// centered watermark.
final class PdfChromeBuilder {
  const PdfChromeBuilder({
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

  // ══════════════════════════════════════════════════════════════
  //  FULL-BLEED EXECUTIVE COVER PAGE
  // ══════════════════════════════════════════════════════════════

  pw.Widget buildCoverPage(
    DocumentRenderOptions options,
    DocumentPageProfile profile,
  ) {
    final chrome = tokens.theme.pageChrome;
    final typography = tokens.theme.typography;
    final spacing = tokens.theme.spacing;
    final radius = tokens.theme.radius;
    final entries = options.coverMetadata.entries.toList();
    final branding = options.branding;
    final orgName = branding?.organizationName;
    final tagline = branding?.tagline?.trim() ?? '';
    final systemBadge = branding?.systemBadgeText;
    final footerSystemName = branding?.systemName;

    return pw.FullPage(
      ignoreMargins: true,
      child: pw.Stack(
        children: [
          if (options.watermark != null)
            pw.Positioned.fill(
              child: buildWatermark(options.watermark!, profile),
            ),

          // Decorative vertical edge accent line
          pw.Positioned(
            top: 120,
            left: isRtl ? null : 0,
            right: isRtl ? 0 : null,
            child: pw.Container(
              width: 3,
              height: 420,
              color: PdfThemeTokens.solidTint(tokens.primary, 0.20),
            ),
          ),

          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Top full-bleed gradient strip
              pw.Container(
                width: double.infinity,
                padding: pw.EdgeInsets.symmetric(
                  horizontal: spacing.coverInset,
                  vertical: chrome.runningHeaderGap,
                ),
                decoration: pw.BoxDecoration(
                  gradient: pw.LinearGradient(
                    colors: [tokens.primary, tokens.secondary],
                    begin: isRtl
                        ? pw.Alignment.centerRight
                        : pw.Alignment.centerLeft,
                    end: isRtl
                        ? pw.Alignment.centerLeft
                        : pw.Alignment.centerRight,
                  ),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Expanded(
                      child: pw.Row(
                        mainAxisSize: pw.MainAxisSize.min,
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        children: [
                          if (branding?.logoBytes case final logo?) ...[
                            pw.Container(
                              width: chrome.runningHeaderLogoSize,
                              height: chrome.runningHeaderLogoSize,
                              padding: pw.EdgeInsets.all(
                                spacing.elementGap / 2,
                              ),
                              decoration: pw.BoxDecoration(
                                color: PdfColors.white,
                                borderRadius: pw.BorderRadius.all(
                                  pw.Radius.circular(math.min(radius.badge, 6)),
                                ),
                              ),
                              child: pw.Image(
                                pw.MemoryImage(logo),
                                fit: pw.BoxFit.contain,
                              ),
                            ),
                            pw.SizedBox(width: chrome.runningHeaderGap),
                          ],
                          pw.Expanded(
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              mainAxisSize: pw.MainAxisSize.min,
                              children: [
                                if (orgName != null)
                                  buildText(
                                    orgName,
                                    direction: _dir,
                                    fontWeight: DocumentFontWeight.bold,
                                    style: pw.TextStyle(
                                      fontSize: typography.titleSize,
                                      color: PdfColors.white,
                                    ),
                                  ),
                                if (tagline.isNotEmpty)
                                  pw.Padding(
                                    padding: const pw.EdgeInsets.only(top: 2),
                                    child: buildText(
                                      tagline,
                                      direction: _dir,
                                      fontWeight: DocumentFontWeight.light,
                                      style: pw.TextStyle(
                                        fontSize: typography.captionSize,
                                        color: PdfThemeTokens.solidTint(
                                          tokens.primary,
                                          0.15,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 12),
                    if (systemBadge != null)
                      buildText(
                        systemBadge,
                        direction: DocumentTextDirection.leftToRight,
                        fontWeight: DocumentFontWeight.semiBold,
                        style: pw.TextStyle(
                          fontSize: typography.labelSize,
                          color: PdfColors.white,
                        ),
                      ),
                  ],
                ),
              ),

              // Hero title & metadata dossier zone
              pw.Expanded(
                child: pw.Padding(
                  padding: pw.EdgeInsets.symmetric(
                    horizontal: spacing.coverInset + spacing.blockGap,
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.SizedBox(
                        height: spacing.coverInset + spacing.sectionGap,
                      ),
                      pw.Container(
                        width: spacing.coverInset * 2,
                        height: tokens.theme.metrics.accentBarHeight,
                        decoration: pw.BoxDecoration(
                          color: tokens.primary,
                          borderRadius: pw.BorderRadius.all(
                            pw.Radius.circular(
                              math.min(
                                radius.badge,
                                tokens.theme.metrics.accentBarHeight / 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                      pw.SizedBox(height: spacing.sectionGap),
                      buildText(
                        options.coverTitle ?? 'التقرير التنفيذي',
                        direction: _dir,
                        fontWeight: DocumentFontWeight.bold,
                        style: pw.TextStyle(
                          fontSize: chrome.coverTitleSize,
                          color: tokens.textPrimary,
                        ),
                      ),
                      if (options.coverSubtitle case final subtitle?)
                        pw.Padding(
                          padding: pw.EdgeInsets.only(top: spacing.blockGap),
                          child: buildText(
                            subtitle,
                            direction: _dir,
                            fontWeight: DocumentFontWeight.regular,
                            style: pw.TextStyle(
                              fontSize: chrome.coverSubtitleSize,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ),
                      if (entries.isNotEmpty) ...[
                        pw.SizedBox(height: spacing.sectionGap * 2),
                        pw.Container(
                          width: double.infinity,
                          padding: pw.EdgeInsets.all(spacing.cardPadding * 1.5),
                          decoration: pw.BoxDecoration(
                            color: tokens.surfaceAlt,
                            border: pw.Border.all(
                              color: tokens.border,
                              width: 0.7,
                            ),
                            borderRadius: pw.BorderRadius.all(
                              pw.Radius.circular(radius.card),
                            ),
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < entries.length; i++) ...[
                                if (i > 0)
                                  pw.Container(
                                    height: 0.5,
                                    color: tokens.border,
                                  ),
                                pw.Padding(
                                  padding: pw.EdgeInsets.symmetric(
                                    vertical: spacing.elementGap + 2,
                                  ),
                                  child: pw.Row(
                                    children: [
                                      pw.SizedBox(
                                        width: chrome.coverMetadataKeyWidth,
                                        child: buildText(
                                          entries[i].key,
                                          direction: _dir,
                                          fontWeight: DocumentFontWeight.medium,
                                          style: pw.TextStyle(
                                            fontSize: typography.labelSize,
                                            color: tokens.textMuted,
                                          ),
                                        ),
                                      ),
                                      pw.Expanded(
                                        child: buildText(
                                          entries[i].value,
                                          direction: DocumentTextDirection.auto,
                                          fontWeight:
                                              DocumentFontWeight.semiBold,
                                          style: pw.TextStyle(
                                            fontSize: typography.bodySize,
                                            color: tokens.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Cover bottom institutional bar
              pw.Container(
                width: double.infinity,
                padding: pw.EdgeInsets.symmetric(
                  horizontal: spacing.coverInset,
                  vertical: chrome.coverBottomBandHeight / 2,
                ),
                color: tokens.deepPrimary,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: pw.BoxDecoration(
                        color: tokens.primary,
                        borderRadius: pw.BorderRadius.all(
                          pw.Radius.circular(math.min(radius.badge, 6)),
                        ),
                      ),
                      child: buildText(
                        options.documentClassification,
                        direction: _dir,
                        fontWeight: DocumentFontWeight.bold,
                        style: pw.TextStyle(
                          fontSize: chrome.footerFontSize,
                          color: PdfColors.white,
                        ),
                      ),
                    ),
                    buildText(
                      footerSystemName == null
                          ? _formatTimestamp(options.generatedAt)
                          : '$footerSystemName · ${_formatTimestamp(options.generatedAt)}',
                      direction: DocumentTextDirection.auto,
                      fontWeight: DocumentFontWeight.regular,
                      style: pw.TextStyle(
                        fontSize: chrome.footerFontSize,
                        color: PdfThemeTokens.solidTint(tokens.primary, 0.2),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  3-ZONE BALANCED RUNNING HEADER
  // ══════════════════════════════════════════════════════════════

  pw.Widget buildRunningHeader(
    String titleText,
    DocumentRenderOptions options,
  ) {
    final chrome = tokens.theme.pageChrome;
    final typography = tokens.theme.typography;
    final radius = tokens.theme.radius;
    final branding = options.branding;
    final orgName = branding?.organizationName;
    final tagline = branding?.tagline?.trim() ?? '';
    final category = options.reportCategory?.trim();
    final period = options.reportingPeriod?.trim();
    final refCode = options.reportReferenceCode?.trim();

    return pw.Container(
      margin: pw.EdgeInsets.only(bottom: chrome.runningHeaderBottomGap),
      child: pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // Zone 1: Organization + Framed Logo
              pw.Row(
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  if (branding?.logoBytes case final logo?) ...[
                    pw.Container(
                      width: chrome.runningHeaderLogoSize,
                      height: chrome.runningHeaderLogoSize,
                      padding: pw.EdgeInsets.all(
                        tokens.theme.spacing.elementGap / 2,
                      ),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.white,
                        border: pw.Border.all(color: tokens.border, width: 0.5),
                        borderRadius: pw.BorderRadius.all(
                          pw.Radius.circular(math.min(radius.badge, 6)),
                        ),
                      ),
                      child: pw.Image(
                        pw.MemoryImage(logo),
                        fit: pw.BoxFit.contain,
                      ),
                    ),
                    pw.SizedBox(width: chrome.runningHeaderGap),
                  ],
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    mainAxisSize: pw.MainAxisSize.min,
                    children: [
                      if (orgName != null)
                        buildText(
                          orgName,
                          direction: _dir,
                          fontWeight: DocumentFontWeight.bold,
                          style: pw.TextStyle(
                            fontSize: typography.labelSize,
                            color: tokens.textPrimary,
                          ),
                        ),
                      if (tagline.isNotEmpty)
                        buildText(
                          tagline,
                          direction: _dir,
                          fontWeight: DocumentFontWeight.regular,
                          style: pw.TextStyle(
                            fontSize: typography.captionSize,
                            color: tokens.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(width: chrome.runningHeaderGap),
              // Zone 2: Report Title + Category / Period
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    buildText(
                      titleText,
                      direction: _dir,
                      fontWeight: DocumentFontWeight.semiBold,
                      style: pw.TextStyle(
                        fontSize: tokens.theme.typography.labelSize,
                        color: tokens.deepPrimary,
                      ),
                    ),
                    if ((category != null && category.isNotEmpty) ||
                        (period != null && period.isNotEmpty))
                      buildText(
                        [
                          if (category != null && category.isNotEmpty) category,
                          if (period != null && period.isNotEmpty) period,
                        ].join('  •  '),
                        direction: DocumentTextDirection.auto,
                        fontWeight: DocumentFontWeight.regular,
                        style: pw.TextStyle(
                          fontSize: chrome.pageNumberFontSize,
                          color: tokens.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              // Zone 3: Tinted Report Reference Badge
              if (refCode != null && refCode.isNotEmpty) ...[
                pw.SizedBox(width: chrome.runningHeaderGap),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: pw.BoxDecoration(
                    color: PdfThemeTokens.solidTint(tokens.primary, 0.07),
                    border: pw.Border.all(
                      color: PdfThemeTokens.solidTint(tokens.primary, 0.25),
                      width: 0.5,
                    ),
                    borderRadius: pw.BorderRadius.all(
                      pw.Radius.circular(math.min(radius.badge, 6)),
                    ),
                  ),
                  child: buildText(
                    refCode,
                    direction: DocumentTextDirection.leftToRight,
                    fontWeight: DocumentFontWeight.semiBold,
                    style: pw.TextStyle(
                      fontSize: tokens.theme.typography.captionSize,
                      color: tokens.deepPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          pw.SizedBox(height: tokens.theme.spacing.elementGap + 1),
          pw.Container(
            width: double.infinity,
            height: tokens.theme.metrics.accentBarHeight / 2,
            color: tokens.primary,
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  2-ROW ENTERPRISE COLOPHON FOOTER (WITH HOST-SUPPLIED BRANDING)
  // ══════════════════════════════════════════════════════════════

  pw.Widget buildRunningFooter(
    String? footerText,
    String? pageNumber,
    DocumentRenderOptions options,
  ) {
    final chrome = tokens.theme.pageChrome;
    final spacing = tokens.theme.spacing;
    final radius = tokens.theme.radius;
    final branding = options.branding;
    final systemName = branding?.systemName;
    final footerAttribution = branding?.footerAttribution;
    final appLogo = branding?.appLogoBytes ?? branding?.logoBytes;
    final defaultFooterText = systemName == null
        ? _formatTimestamp(options.generatedAt)
        : '$systemName · ${_formatTimestamp(options.generatedAt)}';

    return pw.Container(
      margin: pw.EdgeInsets.only(top: chrome.footerTopGap),
      child: pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Container(
            width: double.infinity,
            height: tokens.theme.metrics.accentBarHeight / 2,
            color: tokens.primary,
          ),
          pw.SizedBox(height: spacing.elementGap + 1),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Expanded(
                child: buildText(
                  footerText ?? defaultFooterText,
                  direction: _dir,
                  fontWeight: DocumentFontWeight.regular,
                  style: pw.TextStyle(
                    fontSize: chrome.footerFontSize,
                    color: tokens.textSecondary,
                  ),
                ),
              ),
              if (pageNumber != null) ...[
                pw.SizedBox(width: spacing.elementGap + 1),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: pw.BoxDecoration(
                    color: tokens.primary,
                    borderRadius: pw.BorderRadius.all(
                      pw.Radius.circular(math.min(radius.badge, 6)),
                    ),
                  ),
                  child: buildText(
                    pageNumber,
                    direction: DocumentTextDirection.leftToRight,
                    fontWeight: DocumentFontWeight.bold,
                    style: pw.TextStyle(
                      fontSize: chrome.pageNumberFontSize,
                      color: PdfColors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
          pw.SizedBox(height: spacing.elementGap),
          if (appLogo != null || footerAttribution != null)
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Row(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    if (appLogo != null) ...[
                      pw.Container(
                        width: 18,
                        height: 18,
                        padding: const pw.EdgeInsets.all(1.5),
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(
                            color: tokens.border,
                            width: 0.5,
                          ),
                          borderRadius: const pw.BorderRadius.all(
                            pw.Radius.circular(3),
                          ),
                        ),
                        child: pw.Image(
                          pw.MemoryImage(appLogo),
                          fit: pw.BoxFit.contain,
                        ),
                      ),
                      pw.SizedBox(width: 6),
                    ],
                    if (footerAttribution != null)
                      buildText(
                        footerAttribution,
                        direction: _dir,
                        fontWeight: DocumentFontWeight.medium,
                        style: pw.TextStyle(
                          fontSize: chrome.footerFontSize,
                          color: tokens.textMuted,
                        ),
                      ),
                  ],
                ),
                buildText(
                  _formatTimestamp(options.generatedAt),
                  direction: DocumentTextDirection.leftToRight,
                  fontWeight: DocumentFontWeight.regular,
                  style: pw.TextStyle(
                    fontSize: chrome.footerFontSize,
                    color: tokens.textMuted,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  STRAIGHT CENTERED WATERMARK (ZERO ROTATION)
  // ══════════════════════════════════════════════════════════════

  pw.Widget buildWatermark(
    DocumentWatermark watermark,
    DocumentPageProfile profile,
  ) {
    final image = pw.Image(
      pw.MemoryImage(watermark.imageBytes),
      width: profile.widthPoints * watermark.widthFactor,
      height: profile.heightPoints * watermark.heightFactor,
      fit: pw.BoxFit.contain,
    );
    return pw.Center(
      child: pw.Opacity(
        opacity: watermark.opacity,
        child: watermark.angleRadians == 0
            ? image
            : pw.Transform.rotate(angle: watermark.angleRadians, child: image),
      ),
    );
  }

  String _formatTimestamp(DateTime value) =>
      value.toIso8601String().replaceFirst('T', ' ').substring(0, 19);
}
