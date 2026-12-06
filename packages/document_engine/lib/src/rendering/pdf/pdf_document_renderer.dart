import 'dart:developer' as developer;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../document/document_branding.dart';
import '../../document/document_locale.dart';
import '../../document/document_node.dart';
import '../../document/document_snapshot.dart';
import '../../document/document_theme_definition.dart';
import '../../document/document_value.dart';
import '../../templates/document_template_definition.dart';
import '../../templates/template_capabilities.dart';
import '../document_page_profile.dart';
import '../document_render_options.dart';
import '../document_render_result.dart';
import '../document_renderer.dart';
import 'document_font_weight.dart';
import 'payv_text_shaping_provider.dart';
import 'pdf_chrome_builder.dart';
import 'pdf_font_face_cache.dart';
import 'pdf_section_components.dart';
import 'pdf_theme_tokens.dart';
import 'shaped_pdf_paragraph.dart';
import 'shaped_pdf_text_line.dart';

final Expando<Map<DocumentFontRole, pw.Font>> _brandingFontFaces =
    Expando<Map<DocumentFontRole, pw.Font>>(
      'document-engine-branding-font-faces',
    );

/// PDF backend for bounded, non-official client-side documents.
///
/// RTL and mixed-direction text require an explicitly injected, licensed
/// OpenType shaping provider. The default configuration remains fail-closed.
final class PdfDocumentRenderer implements DocumentRenderer {
  const PdfDocumentRenderer({this.textShapingProvider, this.onRenderError});

  /// OpenType/BiDi provider injected by the host after loading a licensed font.
  /// It is deliberately injected rather than loading Flutter assets here.
  final PayvTextShapingProvider? textShapingProvider;

  /// Optional host diagnostic hook. Raw exceptions never enter render results.
  final void Function(Object error, StackTrace stackTrace)? onRenderError;

  @override
  String get rendererId => 'document-engine.pdf';

  @override
  String get rendererVersion => '1.4.0';

  @override
  Future<DocumentRenderResult> render({
    required DocumentSnapshot snapshot,
    required DocumentTemplateDefinition template,
    required DocumentRenderOptions options,
  }) async {
    final validationFailure = _validate(snapshot, template, options);
    if (validationFailure != null) return validationFailure;

    try {
      final document = pw.Document(
        compress: true,
        title: snapshot.metadata.title,
        subject: snapshot.metadata.subtitle ?? '',
        creator: rendererId,
        producer: 'document_engine $rendererVersion',
      );
      final profile = template.pageProfile;
      final pageFormat = PdfPageFormat(
        profile.widthPoints,
        profile.heightPoints,
      );
      int? pageCount;
      final tokens = PdfThemeTokens.fromTheme(template.theme);
      final isRtl =
          snapshot.metadata.locale.direction ==
          DocumentTextDirection.rightToLeft;
      final pageTextDirection = isRtl
          ? pw.TextDirection.rtl
          : pw.TextDirection.ltr;
      final firstContentPageNumber = options.coverPage ? 2 : 1;
      pw.Widget buildShapedText(
        String text, {
        pw.TextStyle? style,
        pw.TextAlign? textAlign,
        DocumentTextDirection direction = DocumentTextDirection.auto,
        DocumentFontWeight fontWeight = DocumentFontWeight.regular,
      }) => _text(
        text,
        style: style,
        textAlign: textAlign,
        direction: direction,
        fontWeight: fontWeight,
        branding: options.branding,
      );
      final chrome = PdfChromeBuilder(
        tokens: tokens,
        buildText: buildShapedText,
        isRtl: isRtl,
      );
      final sections = PdfSectionComponents(
        tokens: tokens,
        buildText: buildShapedText,
        isRtl: isRtl,
      );

      if (options.coverPage) {
        document.addPage(
          pw.Page(
            theme: _pdfTheme(options.branding, textShapingProvider),
            pageFormat: pageFormat,
            textDirection: pageTextDirection,
            margin: pw.EdgeInsets.zero,
            build: (_) => chrome.buildCoverPage(options, profile),
          ),
        );
      }

      document.addPage(
        pw.MultiPage(
          pageTheme: pw.PageTheme(
            pageFormat: pageFormat,
            theme: _pdfTheme(options.branding, textShapingProvider),
            textDirection: pageTextDirection,
            margin: pw.EdgeInsets.fromLTRB(
              profile.marginLeft,
              profile.marginTop,
              profile.marginRight,
              profile.marginBottom,
            ),
            buildBackground: options.watermark == null
                ? null
                : (_) => chrome.buildWatermark(options.watermark!, profile),
          ),
          maxPages: options.maxPages - (options.coverPage ? 1 : 0),
          header: (context) {
            final text = context.pageNumber == firstContentPageNumber
                ? options.firstPageHeaderText ?? options.headerText
                : options.headerText;
            if (text == null) return pw.SizedBox();
            return chrome.buildRunningHeader(text, options);
          },
          footer: (context) {
            final text = context.pageNumber == firstContentPageNumber
                ? options.firstPageFooterText ?? options.footerText
                : options.footerText;
            pageCount = context.pagesCount;
            if (text == null && !options.showPageNumbers) {
              return pw.SizedBox();
            }
            return chrome.buildRunningFooter(
              text,
              options.showPageNumbers
                  ? '${context.pageNumber} / ${context.pagesCount}'
                  : null,
              options,
            );
          },
          build: (_) =>
              _buildContent(snapshot, template, options.branding, sections),
        ),
      );

      final bytes = await document.save();
      return DocumentRenderSuccess(
        DocumentArtifact(
          documentId: snapshot.metadata.id,
          templateId: template.id,
          templateVersion: template.version,
          schemaVersion: snapshot.schemaVersion,
          rendererId: rendererId,
          rendererVersion: rendererVersion,
          generatedAt: options.generatedAt,
          bytes: bytes,
          pageCount: pageCount,
        ),
      );
    } catch (error, stackTrace) {
      developer.log(
        'DOCUMENT_ENGINE_PDF_RENDER_FAILURE: $error',
        name: 'document_engine.pdf',
        error: error,
        stackTrace: stackTrace,
      );
      onRenderError?.call(error, stackTrace);
      final message = error.toString().toLowerCase();
      final isPageLimit =
          message.contains('toomanypagesexception') ||
          message.contains('maximum number of pages');
      return DocumentRenderFailure(
        code: isPageLimit
            ? DocumentRenderFailureCode.pageLimitExceeded
            : DocumentRenderFailureCode.renderingFailure,
        message: isPageLimit
            ? 'The document exceeded the configured page limit.'
            : 'The PDF renderer could not generate this document.',
      );
    }
  }

  DocumentRenderFailure? _validate(
    DocumentSnapshot snapshot,
    DocumentTemplateDefinition template,
    DocumentRenderOptions options,
  ) {
    if (snapshot.metadata.documentTypeId != template.documentTypeId) {
      return const DocumentRenderFailure(
        code: DocumentRenderFailureCode.templateMismatch,
        message: 'The selected template does not support this document type.',
      );
    }

    if (!template.supportsLocale(snapshot.metadata.locale.languageTag)) {
      return const DocumentRenderFailure(
        code: DocumentRenderFailureCode.unsupportedLocale,
        message: 'The selected template does not support this document locale.',
      );
    }

    final locale = snapshot.metadata.locale.languageTag.toLowerCase();
    if (textShapingProvider == null &&
        (snapshot.metadata.locale.direction ==
                DocumentTextDirection.rightToLeft ||
            RegExp(r'^(ar|fa|ur|he|ps|sd)(-|$)').hasMatch(locale) ||
            _containsUnshapedRtl(snapshot, options))) {
      return const DocumentRenderFailure(
        code: DocumentRenderFailureCode.unsupportedTextShaping,
        message:
            'This PDF backend does not yet support complex RTL text shaping.',
      );
    }

    final nodes = snapshot.sections.expand((section) => section.nodes);
    final requiredCapabilities = <TemplateCapability>[];
    if (options.showPageNumbers) {
      requiredCapabilities.add(TemplateCapability.pageNumbering);
    }
    if (options.headerText != null || options.firstPageHeaderText != null) {
      requiredCapabilities.add(TemplateCapability.repeatingHeader);
    }
    if (options.footerText != null || options.firstPageFooterText != null) {
      requiredCapabilities.add(TemplateCapability.repeatingFooter);
    }
    if (options.coverPage) {
      requiredCapabilities.add(TemplateCapability.coverPage);
    }
    if (nodes.any((node) => node is DocumentTable)) {
      requiredCapabilities.add(TemplateCapability.tables);
    }
    if (nodes.any(
      (node) => node is DocumentMetric || node is DocumentMetricGrid,
    )) {
      requiredCapabilities.add(TemplateCapability.metrics);
    }
    if (nodes.any((node) => node is DocumentChart)) {
      requiredCapabilities.add(TemplateCapability.charts);
    }
    if (nodes.any((node) => node is DocumentImage)) {
      requiredCapabilities.add(TemplateCapability.images);
    }
    if (nodes.any((node) => node is DocumentQrCode)) {
      requiredCapabilities.add(TemplateCapability.qrCodes);
    }
    if (nodes.any((node) => node is DocumentSignatureArea)) {
      requiredCapabilities.add(TemplateCapability.signatureArea);
    }
    if (options.watermark != null) {
      requiredCapabilities.add(TemplateCapability.watermark);
    }
    if (!template.capabilities.supportsAll(requiredCapabilities)) {
      return const DocumentRenderFailure(
        code: DocumentRenderFailureCode.unsupportedCapability,
        message: 'The selected template does not declare all requested capabilities.',
      );
    }

    final orientationCapability =
        template.pageProfile.orientation == DocumentPageOrientation.portrait
        ? TemplateCapability.portraitPage
        : TemplateCapability.landscapePage;
    if (!template.capabilities.supports(orientationCapability)) {
      return const DocumentRenderFailure(
        code: DocumentRenderFailureCode.unsupportedCapability,
        message:
            'The selected template does not support this page orientation.',
      );
    }
    return null;
  }

  bool _containsUnshapedRtl(
    DocumentSnapshot snapshot,
    DocumentRenderOptions options,
  ) {
    final rtlPattern = RegExp(r'[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]');
    final branding = options.branding;
    final optionTexts = <String?>[
      options.headerText,
      options.footerText,
      options.firstPageHeaderText,
      options.firstPageFooterText,
      options.coverTitle,
      options.coverSubtitle,
      ...options.coverMetadata.keys,
      ...options.coverMetadata.values,
      branding?.organizationName,
      branding?.tagline,
    ];
    if (optionTexts.any(
      (value) => value != null && rtlPattern.hasMatch(value),
    )) {
      return true;
    }
    if (rtlPattern.hasMatch(snapshot.metadata.title) ||
        (snapshot.metadata.subtitle != null &&
            rtlPattern.hasMatch(snapshot.metadata.subtitle!))) {
      return true;
    }
    for (final section in snapshot.sections) {
      if (section.title != null && rtlPattern.hasMatch(section.title!)) {
        return true;
      }
      for (final node in section.nodes) {
        if (node case DocumentParagraph(:final text, :final direction)) {
          if (direction == DocumentTextDirection.rightToLeft ||
              rtlPattern.hasMatch(text)) {
            return true;
          }
        } else if (node case DocumentHeading(:final text, :final direction)) {
          if (direction == DocumentTextDirection.rightToLeft ||
              rtlPattern.hasMatch(text)) {
            return true;
          }
        } else if (node case DocumentMetric(
          :final label,
          :final value,
          :final caption,
        )) {
          if (rtlPattern.hasMatch(label) ||
              rtlPattern.hasMatch(_valueText(value)) ||
              (caption != null && rtlPattern.hasMatch(caption))) {
            return true;
          }
        } else if (node case DocumentMetricGrid(:final metrics)) {
          if (metrics.any(
            (metric) =>
                rtlPattern.hasMatch(metric.label) ||
                rtlPattern.hasMatch(_valueText(metric.value)) ||
                (metric.caption != null &&
                    rtlPattern.hasMatch(metric.caption!)),
          )) {
            return true;
          }
        } else if (node case DocumentChart(
          :final title,
          :final subtitle,
          :final series,
        )) {
          if (rtlPattern.hasMatch(title) ||
              (subtitle != null && rtlPattern.hasMatch(subtitle)) ||
              series.any(
                (item) =>
                    rtlPattern.hasMatch(item.label) ||
                    item.points.any(
                      (point) =>
                          rtlPattern.hasMatch(point.label) ||
                          (point.displayValue != null &&
                              rtlPattern.hasMatch(point.displayValue!)),
                    ),
              )) {
            return true;
          }
        } else if (node case DocumentImage(:final caption)) {
          if (caption != null && rtlPattern.hasMatch(caption)) return true;
        } else if (node case DocumentQrCode(:final caption)) {
          if (caption != null && rtlPattern.hasMatch(caption)) return true;
        } else if (node case DocumentSignatureArea(
          :final label,
          :final signerName,
          :final roleLabel,
          :final approvalReference,
        )) {
          if (rtlPattern.hasMatch(label) ||
              (signerName != null && rtlPattern.hasMatch(signerName)) ||
              (roleLabel != null && rtlPattern.hasMatch(roleLabel)) ||
              (approvalReference != null &&
                  rtlPattern.hasMatch(approvalReference))) {
            return true;
          }
        } else if (node case DocumentTable(:final columns, :final rows)) {
          if (columns.any((column) => rtlPattern.hasMatch(column.label))) {
            return true;
          }
          for (final row in rows) {
            if (row.cells.any(
              (cell) =>
                  cell.direction == DocumentTextDirection.rightToLeft ||
                  rtlPattern.hasMatch(_valueText(cell.value)),
            )) {
              return true;
            }
          }
        } else if (node case DocumentInfoGrid(:final items)) {
          if (items.any(
            (item) =>
                item.direction == DocumentTextDirection.rightToLeft ||
                rtlPattern.hasMatch(item.label) ||
                rtlPattern.hasMatch(_valueText(item.value)),
          )) {
            return true;
          }
        } else if (node case DocumentStatusBanner(
          :final label,
          :final detail,
        )) {
          if (rtlPattern.hasMatch(label) ||
              (detail != null && rtlPattern.hasMatch(detail))) {
            return true;
          }
        } else if (node case DocumentFinancialSummary(
          :final title,
          :final lines,
        )) {
          if ((title != null && rtlPattern.hasMatch(title)) ||
              lines.any(
                (line) =>
                    rtlPattern.hasMatch(line.label) ||
                    rtlPattern.hasMatch(_valueText(line.value)) ||
                    (line.note != null && rtlPattern.hasMatch(line.note!)),
              )) {
            return true;
          }
        } else if (node case DocumentCallout(:final title, :final body)) {
          if (rtlPattern.hasMatch(title) || rtlPattern.hasMatch(body)) {
            return true;
          }
        }
      }
    }
    return false;
  }

  List<pw.Widget> _buildContent(
    DocumentSnapshot snapshot,
    DocumentTemplateDefinition template,
    DocumentBranding? branding,
    PdfSectionComponents sections,
  ) {
    final layout = template.layout;
    final isRtl =
        snapshot.metadata.locale.direction == DocumentTextDirection.rightToLeft;
    final theme = template.theme;
    final colors = theme.colors;
    final typography = theme.typography;
    final spacing = theme.spacing;
    final radius = theme.radius;
    final primary = _pdfColor(colors.primary);
    final secondary = _pdfColor(colors.secondary);
    final accent = _pdfColor(colors.accent);
    final surface = _pdfColor(colors.surfaceSubtle);
    final textColor = _pdfColor(colors.textPrimary);
    final muted = _pdfColor(colors.textMuted);
    final titleSize = switch (layout) {
      DocumentTemplateLayout.standard => typography.titleSize,
      DocumentTemplateLayout.executive => typography.displaySize,
      DocumentTemplateLayout.compact => typography.sectionSize,
      DocumentTemplateLayout.receipt => typography.titleSize,
    };
    final widgets = <pw.Widget>[
      if (branding?.logoBytes case final logo?)
        pw.Align(
          alignment: layout == DocumentTemplateLayout.receipt
              ? pw.Alignment.center
              : pw.Alignment.centerLeft,
          child: pw.Container(
            height: layout == DocumentTemplateLayout.compact
                ? template.theme.pageChrome.runningHeaderLogoSize
                : template.theme.pageChrome.runningHeaderLogoSize * 1.5,
            margin: pw.EdgeInsets.only(bottom: template.theme.spacing.blockGap),
            child: pw.Image(pw.MemoryImage(logo), fit: pw.BoxFit.contain),
          ),
        ),
      if (branding != null && layout != DocumentTemplateLayout.compact)
        pw.Container(
          width: double.infinity,
          padding: pw.EdgeInsets.symmetric(
            horizontal: spacing.cardPadding,
            vertical: spacing.elementGap + 2,
          ),
          decoration: pw.BoxDecoration(
            color: surface,
            borderRadius: pw.BorderRadius.all(pw.Radius.circular(radius.card)),
          ),
          child: pw.Column(
            crossAxisAlignment: layout == DocumentTemplateLayout.receipt
                ? pw.CrossAxisAlignment.center
                : pw.CrossAxisAlignment.start,
            children: [
              _text(
                branding.organizationName,
                style: pw.TextStyle(
                  fontSize: typography.bodySize,
                  color: textColor,
                ),
                textAlign: layout == DocumentTemplateLayout.receipt
                    ? pw.TextAlign.center
                    : pw.TextAlign.left,
                fontWeight: DocumentFontWeight.medium,
              ),
              if (branding.tagline case final tagline?)
                pw.Padding(
                  padding: pw.EdgeInsets.only(top: spacing.elementGap / 2),
                  child: _text(
                    tagline,
                    style: pw.TextStyle(
                      fontSize: typography.captionSize,
                      color: muted,
                    ),
                    textAlign: layout == DocumentTemplateLayout.receipt
                        ? pw.TextAlign.center
                        : pw.TextAlign.left,
                    fontWeight: DocumentFontWeight.extraLight,
                  ),
                ),
            ],
          ),
        ),
      if (layout == DocumentTemplateLayout.executive)
        pw.Container(
          margin: pw.EdgeInsets.only(
            top: spacing.blockGap,
            bottom: spacing.sectionGap,
          ),
          child: pw.Row(
            children: [
              pw.Expanded(
                flex: 3,
                child: pw.Container(
                  height: theme.metrics.accentBarHeight,
                  color: primary,
                ),
              ),
              pw.Expanded(
                child: pw.Container(
                  height: theme.metrics.accentBarHeight,
                  color: accent,
                ),
              ),
            ],
          ),
        ),
      pw.Header(
        level: 0,
        child: _text(
          snapshot.metadata.title,
          textAlign: layout == DocumentTemplateLayout.receipt
              ? pw.TextAlign.center
              : isRtl
              ? pw.TextAlign.right
              : pw.TextAlign.left,
          style: pw.TextStyle(
            fontSize: titleSize,
            fontWeight: pw.FontWeight.bold,
            color: layout == DocumentTemplateLayout.executive
                ? primary
                : textColor,
          ),
        ),
      ),
    ];
    if (snapshot.metadata.subtitle case final subtitle?) {
      widgets.add(
        _paragraph(
          subtitle,
          style: pw.TextStyle(
            fontSize: layout == DocumentTemplateLayout.compact
                ? typography.captionSize
                : typography.bodySize,
            color: muted,
          ),
          textAlign: layout == DocumentTemplateLayout.receipt
              ? pw.TextAlign.center
              : isRtl
              ? pw.TextAlign.right
              : pw.TextAlign.left,
          fontWeight: DocumentFontWeight.light,
        ),
      );
    }
    if (layout == DocumentTemplateLayout.receipt) {
      widgets.add(
        pw.Divider(color: secondary, thickness: theme.tables.borderWidth * 2),
      );
    }

    for (final section in snapshot.sections) {
      if (section.title case final title?) {
        widgets.add(
          pw.Header(
            level: 1,
            child: _text(
              title,
              style: pw.TextStyle(
                fontSize: layout == DocumentTemplateLayout.compact
                    ? typography.bodySize
                    : typography.sectionSize,
                fontWeight: pw.FontWeight.bold,
                color: layout == DocumentTemplateLayout.executive
                    ? primary
                    : null,
              ),
              fontWeight: DocumentFontWeight.semiBold,
              branding: branding,
            ),
          ),
        );
      }
      for (var nodeIndex = 0; nodeIndex < section.nodes.length; nodeIndex++) {
        final node = section.nodes[nodeIndex];
        if (node is DocumentHeading &&
            node.level == 2 &&
            layout == DocumentTemplateLayout.executive &&
            nodeIndex + 1 < section.nodes.length &&
            section.nodes[nodeIndex + 1] is DocumentChart) {
          final chart = section.nodes[++nodeIndex] as DocumentChart;
          widgets.add(
            pw.NewPage(
              freeSpace: _chartOpeningSpace(
                template.theme,
                hasSectionTitle: true,
              ),
            ),
          );
          widgets.addAll(
            _chartWidgets(
              chart,
              template.theme,
              sections,
              isRtl: isRtl,
              sectionTitle: node.text,
            ),
          );
          continue;
        }
        switch (node) {
          case DocumentParagraph(:final text, :final direction, :final weight):
            widgets.add(
              _paragraph(
                text,
                direction: direction,
                fontWeight: _pdfFontWeight(weight),
                branding: branding,
              ),
            );
          case DocumentHeading(
            :final text,
            :final level,
            :final direction,
            :final weight,
          ):
            if (level == 2 && layout == DocumentTemplateLayout.executive) {
              widgets.add(sections.buildSectionTitleBar(text));
            } else {
              widgets.add(
                pw.Header(
                  level: level > 5 ? 5 : level,
                  child: _text(
                    text,
                    direction: direction,
                    fontWeight: _pdfFontWeight(weight),
                    branding: branding,
                  ),
                ),
              );
            }
          case DocumentMetric(:final label, :final value, :final caption):
            widgets.add(
              sections.buildKpiCard(
                label: label,
                value: _valueText(value),
                caption: caption,
                accentColor: sections.tokens.primary,
              ),
            );
          case DocumentMetricGrid(:final metrics, :final columns):
            widgets.add(
              _metricGridWidget(metrics, columns, template.theme, sections),
            );
          case DocumentTable(:final columns, :final rows, :final style):
            widgets.add(
              sections.buildTable(
                columns: columns,
                rows: rows,
                style: style,
                formatValue: (value) => _valueText(value as DocumentValue),
              ),
            );
          case DocumentChart():
            widgets.add(
              pw.NewPage(
                freeSpace: _chartOpeningSpace(
                  template.theme,
                  hasSectionTitle: false,
                ),
              ),
            );
            widgets.addAll(
              _chartWidgets(node, template.theme, sections, isRtl: isRtl),
            );
          case DocumentImage():
            widgets.add(_imageWidget(node));
          case DocumentQrCode():
            widgets.add(_qrCodeWidget(node));
          case DocumentSignatureArea():
            widgets.add(_signatureAreaWidget(node));
          case DocumentInfoGrid():
            widgets.add(_infoGridWidget(node, template.theme));
          case DocumentStatusBanner():
            widgets.add(_statusBannerWidget(node, template.theme));
          case DocumentFinancialSummary():
            widgets.add(_financialSummaryWidget(node, template.theme));
          case DocumentCallout():
            widgets.add(_calloutWidget(node, template.theme));
          case DocumentDivider():
            widgets.add(_dividerWidget(node, template.theme));
          case DocumentPageBreak():
            widgets.add(pw.NewPage());
        }
      }
    }
    return widgets;
  }

  pw.Widget _infoGridWidget(
    DocumentInfoGrid node,
    DocumentThemeDefinition theme,
  ) {
    final compact = node.compact;
    final surface = _pdfColor(theme.colors.surfaceSubtle);
    final textColor = _pdfColor(theme.colors.textPrimary);
    final muted = _pdfColor(theme.colors.textMuted);
    final rows = <pw.Widget>[];

    for (var start = 0; start < node.items.length; start += node.columns) {
      final row = node.items.skip(start).take(node.columns).toList();
      rows.add(
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            for (final item in row)
              pw.Expanded(
                child: pw.Container(
                  margin: pw.EdgeInsets.all(theme.spacing.elementGap / 2),
                  padding: pw.EdgeInsets.all(
                    compact
                        ? theme.spacing.compactCardPadding
                        : theme.spacing.cardPadding,
                  ),
                  decoration: pw.BoxDecoration(
                    color: surface,
                    border: pw.Border.all(
                      color: _pdfColor(theme.colors.border),
                      width: theme.tables.borderWidth,
                    ),
                    borderRadius: pw.BorderRadius.all(
                      pw.Radius.circular(theme.radius.card),
                    ),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      _text(
                        item.label,
                        style: pw.TextStyle(
                          fontSize: compact
                              ? theme.typography.captionSize
                              : theme.typography.labelSize,
                          color: muted,
                        ),
                        fontWeight: _pdfFontWeight(
                          theme.typography.labelWeight,
                        ),
                      ),
                      pw.SizedBox(height: theme.spacing.elementGap),
                      _text(
                        _valueText(item.value),
                        direction: item.direction,
                        style: pw.TextStyle(
                          fontSize: compact
                              ? theme.typography.bodySize
                              : theme.typography.sectionSize,
                          fontWeight: pw.FontWeight.bold,
                          color: textColor,
                        ),
                        fontWeight: _pdfFontWeight(
                          theme.typography.sectionWeight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            for (var empty = row.length; empty < node.columns; empty++)
              pw.Expanded(child: pw.SizedBox()),
          ],
        ),
      );
    }
    return pw.Column(children: rows);
  }

  pw.Widget _statusBannerWidget(
    DocumentStatusBanner node,
    DocumentThemeDefinition theme,
  ) {
    final (toneColor, toneSurface) = _toneColors(node.tone, theme);
    final textColor = _pdfColor(theme.colors.textPrimary);
    final muted = _pdfColor(theme.colors.textMuted);
    return pw.Container(
      margin: pw.EdgeInsets.symmetric(vertical: theme.spacing.blockGap / 2),
      padding: pw.EdgeInsets.symmetric(
        horizontal: theme.spacing.cardPadding,
        vertical: theme.spacing.elementGap + 2,
      ),
      decoration: pw.BoxDecoration(
        color: toneSurface,
        border: pw.Border.all(
          color: toneColor,
          width: theme.tables.borderWidth,
        ),
        borderRadius: pw.BorderRadius.all(
          pw.Radius.circular(theme.radius.callout),
        ),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: theme.metrics.accentBarHeight,
            height: theme.typography.titleSize,
            margin: pw.EdgeInsets.only(
              right: theme.spacing.elementGap + 4,
              top: 1,
            ),
            decoration: pw.BoxDecoration(
              color: toneColor,
              borderRadius: pw.BorderRadius.all(
                pw.Radius.circular(theme.metrics.accentBarHeight / 2),
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _text(
                  node.label,
                  style: pw.TextStyle(
                    color: textColor,
                    fontSize: theme.typography.bodySize,
                    fontWeight: pw.FontWeight.bold,
                  ),
                  fontWeight: _pdfFontWeight(theme.typography.sectionWeight),
                ),
                if (node.detail != null)
                  pw.Padding(
                    padding: pw.EdgeInsets.only(top: theme.spacing.elementGap),
                    child: _text(
                      node.detail!,
                      style: pw.TextStyle(
                        fontSize: theme.typography.captionSize,
                        color: muted,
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

  pw.Widget _financialSummaryWidget(
    DocumentFinancialSummary node,
    DocumentThemeDefinition theme,
  ) {
    final primary = _pdfColor(theme.colors.primary);
    final surface = _pdfColor(theme.colors.surfaceSubtle);
    final textColor = _pdfColor(theme.colors.textPrimary);
    final muted = _pdfColor(theme.colors.textMuted);
    final rows = <pw.Widget>[];

    for (final line in node.lines) {
      final isTotal = line.emphasis == DocumentFinancialEmphasis.total;
      final isOutstanding =
          line.emphasis == DocumentFinancialEmphasis.outstanding;
      final isSecondary = line.emphasis == DocumentFinancialEmphasis.secondary;
      rows.add(
        pw.Container(
          width: double.infinity,
          padding: pw.EdgeInsets.symmetric(
            horizontal: theme.spacing.cardPadding,
            vertical: isTotal
                ? theme.spacing.elementGap + 3
                : theme.spacing.elementGap,
          ),
          decoration: pw.BoxDecoration(
            color: isTotal ? surface : null,
            border: isTotal
                ? pw.Border(
                    top: pw.BorderSide(
                      color: primary,
                      width: theme.tables.borderWidth * 2,
                    ),
                    bottom: pw.BorderSide(
                      color: _pdfColor(theme.colors.border),
                      width: theme.tables.borderWidth,
                    ),
                  )
                : null,
          ),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _text(
                      line.label,
                      style: pw.TextStyle(
                        color: isSecondary ? muted : textColor,
                        fontSize: isTotal
                            ? theme.typography.sectionSize
                            : theme.typography.bodySize,
                        fontWeight: isTotal
                            ? pw.FontWeight.bold
                            : pw.FontWeight.normal,
                      ),
                      fontWeight: _pdfFontWeight(
                        isTotal
                            ? theme.typography.sectionWeight
                            : theme.typography.labelWeight,
                      ),
                    ),
                    if (line.note != null)
                      pw.Padding(
                        padding: pw.EdgeInsets.only(
                          top: theme.spacing.elementGap / 2,
                        ),
                        child: _text(
                          line.note!,
                          style: pw.TextStyle(
                            fontSize: theme.typography.captionSize,
                            color: muted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              pw.SizedBox(width: theme.spacing.blockGap),
              _text(
                _valueText(line.value),
                textAlign: pw.TextAlign.right,
                style: pw.TextStyle(
                  color: isOutstanding
                      ? _pdfColor(theme.colors.danger)
                      : textColor,
                  fontSize: isTotal
                      ? theme.typography.metricValueSize
                      : theme.typography.bodySize,
                  fontWeight: isTotal || isOutstanding
                      ? pw.FontWeight.bold
                      : pw.FontWeight.normal,
                ),
                fontWeight: _pdfFontWeight(
                  isTotal || isOutstanding
                      ? theme.typography.metricWeight
                      : theme.typography.bodyWeight,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return pw.Container(
      margin: pw.EdgeInsets.symmetric(vertical: theme.spacing.blockGap),
      decoration: pw.BoxDecoration(
        color: _pdfColor(theme.colors.surface),
        border: pw.Border.all(
          color: _pdfColor(theme.colors.border),
          width: theme.tables.borderWidth,
        ),
        borderRadius: pw.BorderRadius.all(
          pw.Radius.circular(theme.radius.card),
        ),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(
            height: theme.metrics.accentBarHeight,
            decoration: pw.BoxDecoration(
              color: primary,
              borderRadius: pw.BorderRadius.only(
                topLeft: pw.Radius.circular(theme.radius.card),
                topRight: pw.Radius.circular(theme.radius.card),
              ),
            ),
          ),
          if (node.title != null)
            pw.Padding(
              padding: pw.EdgeInsets.fromLTRB(
                theme.spacing.cardPadding,
                theme.spacing.elementGap + 3,
                theme.spacing.cardPadding,
                theme.spacing.elementGap,
              ),
              child: _text(
                node.title!,
                style: pw.TextStyle(
                  color: primary,
                  fontSize: theme.typography.sectionSize,
                  fontWeight: pw.FontWeight.bold,
                ),
                fontWeight: _pdfFontWeight(theme.typography.sectionWeight),
              ),
            ),
          ...rows,
          pw.SizedBox(height: theme.spacing.elementGap),
        ],
      ),
    );
  }

  pw.Widget _calloutWidget(
    DocumentCallout node,
    DocumentThemeDefinition theme,
  ) {
    final (toneColor, toneSurface) = _toneColors(node.tone, theme);
    final textColor = _pdfColor(theme.colors.textPrimary);
    final muted = _pdfColor(theme.colors.textMuted);
    return pw.Container(
      margin: pw.EdgeInsets.symmetric(vertical: theme.spacing.blockGap / 2),
      padding: pw.EdgeInsets.all(theme.spacing.cardPadding),
      decoration: pw.BoxDecoration(
        color: toneSurface,
        border: pw.Border.all(
          color: toneColor,
          width: theme.tables.borderWidth,
        ),
        borderRadius: pw.BorderRadius.all(
          pw.Radius.circular(theme.radius.callout),
        ),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _text(
            node.title,
            style: pw.TextStyle(
              color: textColor,
              fontSize: theme.typography.bodySize,
              fontWeight: pw.FontWeight.bold,
            ),
            fontWeight: _pdfFontWeight(theme.typography.sectionWeight),
          ),
          pw.SizedBox(height: theme.spacing.elementGap),
          _text(
            node.body,
            style: pw.TextStyle(
              color: muted,
              fontSize: theme.typography.bodySize,
            ),
          ),
        ],
      ),
    );
  }

  (PdfColor, PdfColor) _toneColors(
    DocumentStatusTone tone,
    DocumentThemeDefinition theme,
  ) {
    final color = switch (tone) {
      DocumentStatusTone.neutral => _pdfColor(theme.colors.textMuted),
      DocumentStatusTone.info => _pdfColor(theme.colors.info),
      DocumentStatusTone.success => _pdfColor(theme.colors.success),
      DocumentStatusTone.warning => _pdfColor(theme.colors.warning),
      DocumentStatusTone.danger => _pdfColor(theme.colors.danger),
    };
    return (color, PdfThemeTokens.solidTint(color, 0.07));
  }

  pw.Widget _dividerWidget(
    DocumentDivider node,
    DocumentThemeDefinition theme,
  ) => pw.Container(
    width: double.infinity,
    height: node.thickness ?? theme.tables.borderWidth,
    margin: pw.EdgeInsets.symmetric(
      vertical: node.spacing ?? theme.spacing.blockGap,
    ),
    color: _pdfColor(node.color ?? theme.colors.border),
  );

  pw.Widget _imageWidget(DocumentImage node) {
    final image = pw.Image(
      pw.MemoryImage(node.bytes),
      width: node.widthPoints,
      height: node.heightPoints,
      fit: switch (node.fit) {
        DocumentImageFit.contain => pw.BoxFit.contain,
        DocumentImageFit.cover => pw.BoxFit.cover,
        DocumentImageFit.fill => pw.BoxFit.fill,
      },
    );
    final aligned = pw.Align(
      alignment: switch (node.alignment) {
        DocumentImageAlignment.leading => pw.Alignment.centerLeft,
        DocumentImageAlignment.center => pw.Alignment.center,
        DocumentImageAlignment.trailing => pw.Alignment.centerRight,
      },
      child: image,
    );
    if (node.caption == null) return aligned;
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        aligned,
        pw.SizedBox(height: 4),
        _text(
          node.caption!,
          textAlign: switch (node.alignment) {
            DocumentImageAlignment.leading => pw.TextAlign.left,
            DocumentImageAlignment.center => pw.TextAlign.center,
            DocumentImageAlignment.trailing => pw.TextAlign.right,
          },
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
        ),
      ],
    );
  }

  pw.Widget _qrCodeWidget(DocumentQrCode node) => pw.Column(
    mainAxisSize: pw.MainAxisSize.min,
    crossAxisAlignment: pw.CrossAxisAlignment.center,
    children: [
      pw.BarcodeWidget(
        barcode: pw.Barcode.qrCode(),
        data: node.payload,
        width: node.sizePoints,
        height: node.sizePoints,
      ),
      if (node.caption != null)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 4),
          child: _text(
            node.caption!,
            textAlign: pw.TextAlign.center,
            style: const pw.TextStyle(fontSize: 8),
          ),
        ),
    ],
  );

  pw.Widget _signatureAreaWidget(DocumentSignatureArea node) {
    final details = <pw.Widget>[
      _text(
        node.label,
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        fontWeight: DocumentFontWeight.semiBold,
      ),
      if (node.signerName != null)
        _text(node.signerName!, fontWeight: DocumentFontWeight.medium),
      if (node.roleLabel != null)
        _text(node.roleLabel!, fontWeight: DocumentFontWeight.regular),
      if (node.approvalReference != null)
        _text(
          'Approval reference: ${node.approvalReference!}',
          fontWeight: DocumentFontWeight.regular,
        ),
      if (node.approvedAt != null)
        _text(
          'Approved at: ${formatDocumentTimestamp(node.approvedAt!)}',
          fontWeight: DocumentFontWeight.regular,
        ),
    ];
    final imageBytes = node.visualSignatureBytes;
    return pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 8),
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400, width: 0.6),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: details,
            ),
          ),
          if (imageBytes != null)
            pw.SizedBox(
              width: 112,
              height: 52,
              child: pw.Image(
                pw.MemoryImage(imageBytes),
                fit: pw.BoxFit.contain,
              ),
            ),
        ],
      ),
    );
  }

  pw.ThemeData? _pdfTheme(
    DocumentBranding? branding,
    PayvTextShapingProvider? provider,
  ) {
    if (branding == null) return null;

    final baseFont = provider != null
        ? pdfFontFace(provider, DocumentFontWeight.regular)
        : _brandingFont(branding, const [
            DocumentFontRole.body,
            DocumentFontRole.medium,
            DocumentFontRole.semiBold,
            DocumentFontRole.heading,
            DocumentFontRole.display,
            DocumentFontRole.numeric,
            DocumentFontRole.bold,
          ]);
    final boldFont = provider != null
        ? pdfFontFace(provider, DocumentFontWeight.bold)
        : _brandingFont(branding, const [
            DocumentFontRole.bold,
            DocumentFontRole.heading,
            DocumentFontRole.display,
            DocumentFontRole.semiBold,
            DocumentFontRole.medium,
            DocumentFontRole.body,
            DocumentFontRole.numeric,
          ]);
    if (baseFont == null && boldFont == null) return null;

    return pw.ThemeData.withFont(
      base: baseFont ?? boldFont!,
      bold: boldFont ?? baseFont!,
    );
  }

  pw.Font? _brandingPdfFont(
    DocumentBranding? branding,
    DocumentFontWeight weight,
  ) {
    if (branding == null) return null;
    final roles = switch (weight) {
      DocumentFontWeight.thin => const [
        DocumentFontRole.thin,
        DocumentFontRole.extraLight,
        DocumentFontRole.light,
        DocumentFontRole.body,
      ],
      DocumentFontWeight.extraLight => const [
        DocumentFontRole.extraLight,
        DocumentFontRole.thin,
        DocumentFontRole.light,
        DocumentFontRole.body,
      ],
      DocumentFontWeight.light => const [
        DocumentFontRole.light,
        DocumentFontRole.extraLight,
        DocumentFontRole.body,
      ],
      DocumentFontWeight.regular => const [DocumentFontRole.body],
      DocumentFontWeight.medium => const [
        DocumentFontRole.medium,
        DocumentFontRole.semiBold,
        DocumentFontRole.body,
      ],
      DocumentFontWeight.semiBold => const [
        DocumentFontRole.semiBold,
        DocumentFontRole.medium,
        DocumentFontRole.bold,
      ],
      DocumentFontWeight.bold => const [
        DocumentFontRole.bold,
        DocumentFontRole.display,
        DocumentFontRole.heading,
        DocumentFontRole.semiBold,
      ],
    };
    for (final role in roles) {
      final bytes = branding.fontBytes(role);
      if (bytes != null) {
        final faces = _brandingFontFaces[branding] ??=
            <DocumentFontRole, pw.Font>{};
        return faces.putIfAbsent(
          role,
          () => pw.Font.ttf(ByteData.sublistView(bytes)),
        );
      }
    }
    return null;
  }

  pw.Font? _brandingFont(
    DocumentBranding branding,
    List<DocumentFontRole> roles,
  ) {
    for (final role in roles) {
      final bytes = branding.fontBytes(role);
      if (bytes != null) {
        return pw.Font.ttf(ByteData.sublistView(bytes));
      }
    }
    return null;
  }

  pw.Widget _metricGridWidget(
    List<DocumentMetric> metrics,
    int columns,
    DocumentThemeDefinition theme,
    PdfSectionComponents sections,
  ) {
    final palette = theme.charts.palette.map(_pdfColor).toList(growable: false);
    final rows = <pw.Widget>[];
    for (var start = 0; start < metrics.length; start += columns) {
      final row = metrics.skip(start).take(columns).toList();
      rows.add(
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < row.length; i++)
              pw.Expanded(
                child: pw.Padding(
                  padding: pw.EdgeInsets.all(theme.spacing.elementGap / 2),
                  child: sections.buildKpiCard(
                    label: row[i].label,
                    value: _valueText(row[i].value),
                    caption: row[i].caption,
                    accentColor: palette[(start + i) % palette.length],
                  ),
                ),
              ),
            for (var empty = row.length; empty < columns; empty++)
              pw.Expanded(child: pw.SizedBox()),
          ],
        ),
      );
    }
    return pw.Column(children: rows);
  }

  double _chartOpeningSpace(
    DocumentThemeDefinition theme, {
    required bool hasSectionTitle,
  }) {
    final titleHeight = theme.typography.sectionSize * 1.5;
    final subtitleHeight = theme.typography.captionSize * 1.5;
    final sectionTitleHeight = hasSectionTitle
        ? theme.typography.sectionSize +
              theme.spacing.sectionGap +
              theme.spacing.blockGap
        : 0.0;
    return theme.charts.height +
        titleHeight +
        subtitleHeight +
        sectionTitleHeight +
        theme.spacing.elementGap * 2 +
        24;
  }

  List<pw.Widget> _chartWidgets(
    DocumentChart chart,
    DocumentThemeDefinition theme,
    PdfSectionComponents sections, {
    required bool isRtl,
    String? sectionTitle,
  }) {
    final categories = chart.series.first.points;
    final typography = theme.typography;
    final charts = theme.charts;
    final visualContent = <pw.Widget>[
      if (sectionTitle != null) sections.buildSectionTitleBar(sectionTitle),
      _text(
        chart.title,
        style: pw.TextStyle(
          fontSize: typography.sectionSize,
          fontWeight: pw.FontWeight.bold,
          color: _pdfColor(theme.colors.textPrimary),
        ),
        fontWeight: _pdfFontWeight(typography.sectionWeight),
      ),
      if (chart.subtitle != null)
        _paragraph(
          chart.subtitle!,
          style: pw.TextStyle(
            fontSize: typography.captionSize,
            color: _pdfColor(theme.colors.textMuted),
          ),
        ),
      pw.SvgImage(
        svg: _chartSvg(chart, theme, isRtl: isRtl),
        height: charts.height,
      ),
    ];
    final widgets = <pw.Widget>[
      pw.Inseparable(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          mainAxisSize: pw.MainAxisSize.min,
          children: visualContent,
        ),
      ),
    ];

    if (chart.type == DocumentChartType.bar ||
        chart.type == DocumentChartType.line) {
      widgets.add(
        pw.Padding(
          padding: pw.EdgeInsets.only(top: theme.spacing.elementGap),
          child: pw.Row(
            children: [
              for (final point in categories)
                pw.Expanded(
                  child: _text(
                    point.label,
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(
                      fontSize: typography.captionSize,
                      color: _pdfColor(theme.colors.textMuted),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    if (chart.showLegend) {
      widgets.add(
        pw.Padding(
          padding: pw.EdgeInsets.symmetric(vertical: charts.legendGap),
          child: pw.Wrap(
            spacing: charts.legendGap,
            runSpacing: charts.legendGap,
            children: chart.series.asMap().entries.map((entry) {
              final series = entry.value;
              final colorHex =
                  series.color ??
                  charts.palette[entry.key % charts.palette.length];
              return pw.Row(
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  pw.Container(
                    width: theme.typography.captionSize,
                    height: theme.typography.captionSize,
                    decoration: pw.BoxDecoration(
                      color: _pdfColor(colorHex),
                      shape: pw.BoxShape.circle,
                    ),
                  ),
                  pw.SizedBox(width: theme.spacing.elementGap),
                  _text(
                    series.label,
                    style: pw.TextStyle(
                      fontSize: typography.captionSize,
                      color: _pdfColor(theme.colors.textSecondary),
                    ),
                    fontWeight: _pdfFontWeight(typography.labelWeight),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      );
    }

    widgets.add(_chartDataTable(chart, theme));
    widgets.add(pw.SizedBox(height: theme.spacing.sectionGap));
    return widgets;
  }

  pw.Widget _chartDataTable(
    DocumentChart chart,
    DocumentThemeDefinition theme,
  ) {
    final isCircular =
        chart.type == DocumentChartType.pie ||
        chart.type == DocumentChartType.donut;
    final categories = chart.series.first.points;
    final rows = <pw.TableRow>[
      pw.TableRow(
        repeat: true,
        decoration: pw.BoxDecoration(
          color: _pdfColor(theme.tables.headerBackground),
        ),
        children: [
          _chartTableCell(isCircular ? 'Category' : 'Period', true, theme),
          for (final series in chart.series)
            _chartTableCell(isCircular ? 'Value' : series.label, true, theme),
        ],
      ),
      for (var index = 0; index < categories.length; index++)
        pw.TableRow(
          children: [
            _chartTableCell(categories[index].label, false, theme),
            for (final series in chart.series)
              _chartTableCell(
                series.points[index].displayValue ??
                    series.points[index].value.toString(),
                false,
                theme,
              ),
          ],
        ),
    ];
    return pw.Padding(
      padding: pw.EdgeInsets.only(top: theme.spacing.elementGap),
      child: pw.Table(
        border: theme.tables.showBorders
            ? pw.TableBorder(
                horizontalInside: pw.BorderSide(
                  color: _pdfColor(theme.tables.border),
                  width: theme.tables.borderWidth,
                ),
                bottom: pw.BorderSide(
                  color: _pdfColor(theme.tables.border),
                  width: theme.tables.borderWidth,
                ),
              )
            : null,
        children: rows,
      ),
    );
  }

  pw.Widget _chartTableCell(
    String value,
    bool header,
    DocumentThemeDefinition theme,
  ) => pw.Padding(
    padding: pw.EdgeInsets.symmetric(
      vertical: theme.tables.verticalPadding,
      horizontal: theme.tables.horizontalPadding,
    ),
    child: _text(
      value,
      style: pw.TextStyle(
        fontSize: header
            ? theme.typography.tableHeaderSize
            : theme.typography.tableCellSize,
        fontWeight: header ? pw.FontWeight.bold : pw.FontWeight.normal,
        color: _pdfColor(
          header ? theme.tables.headerText : theme.tables.cellText,
        ),
      ),
      fontWeight: _pdfFontWeight(
        header
            ? theme.typography.tableHeaderWeight
            : theme.typography.tableCellWeight,
      ),
    ),
  );

  String _chartSvg(
    DocumentChart chart,
    DocumentThemeDefinition theme, {
    required bool isRtl,
  }) {
    const width = 600.0;
    final height = theme.charts.height;
    const left = 34.0;
    const right = 16.0;
    const top = 14.0;
    const bottom = 22.0;
    final plotWidth = width - left - right;
    final plotHeight = height - top - bottom;
    final buffer = StringBuffer(
      '<svg xmlns="http://www.w3.org/2000/svg" width="600" height="$height" viewBox="0 0 600 $height">',
    );
    buffer.write(
      '<rect width="600" height="$height" fill="#${theme.charts.background}"/>',
    );

    if (chart.type == DocumentChartType.pie ||
        chart.type == DocumentChartType.donut) {
      final points = chart.series.single.points;
      final total = points.fold<double>(0, (sum, point) => sum + point.value);
      var angle = -math.pi / 2;
      final cx = width / 2;
      final cy = height / 2;
      final radius = math.min(width, height) * 0.39;
      for (var index = 0; index < points.length; index++) {
        final sweep = points[index].value / total * math.pi * 2;
        if (sweep > 0) {
          final end = angle + sweep;
          final x1 = cx + radius * math.cos(angle);
          final y1 = cy + radius * math.sin(angle);
          final x2 = cx + radius * math.cos(end);
          final y2 = cy + radius * math.sin(end);
          final largeArc = sweep > math.pi ? 1 : 0;
          final color =
              theme.charts.palette[index % theme.charts.palette.length];
          buffer.write(
            '<path d="M $cx $cy L $x1 $y1 A $radius $radius 0 $largeArc 1 $x2 $y2 Z" fill="#$color"/>',
          );
        }
        angle += sweep;
      }
      if (chart.type == DocumentChartType.donut) {
        final innerRadius = radius * theme.charts.donutHoleRatio;
        buffer.write(
          '<circle cx="$cx" cy="$cy" r="$innerRadius" fill="#${theme.charts.background}"/>',
        );
      }
    } else {
      final allValues = chart.series
          .expand((series) => series.points.map((point) => point.value))
          .toList();
      var minValue = allValues.reduce((a, b) => a < b ? a : b);
      var maxValue = allValues.reduce((a, b) => a > b ? a : b);
      if (chart.type == DocumentChartType.bar) {
        minValue = minValue < 0 ? minValue : 0;
        maxValue = maxValue > 0 ? maxValue : 0;
      }
      if (minValue == maxValue) maxValue = minValue + 1;
      final range = maxValue - minValue;
      double yFor(double value) =>
          top + (maxValue - value) / range * plotHeight;

      if (chart.showGrid) {
        for (var line = 0; line <= 4; line++) {
          final y = top + plotHeight * line / 4;
          buffer.write(
            '<line x1="$left" y1="$y" x2="${width - right}" y2="$y" stroke="#${theme.charts.grid}" stroke-width="${theme.charts.lineWidth * 0.55}"/>',
          );
        }
      }
      if (chart.type == DocumentChartType.bar) {
        final count = chart.series.first.points.length;
        final groupWidth = plotWidth / count;
        final barWidth = math.min(34.0, groupWidth / (chart.series.length + 1));
        final baseline = yFor(0);
        for (
          var seriesIndex = 0;
          seriesIndex < chart.series.length;
          seriesIndex++
        ) {
          final series = chart.series[seriesIndex];
          final color =
              series.color ??
              theme.charts.palette[seriesIndex % theme.charts.palette.length];
          for (
            var pointIndex = 0;
            pointIndex < series.points.length;
            pointIndex++
          ) {
            final value = series.points[pointIndex].value;
            final visualIndex = isRtl ? count - 1 - pointIndex : pointIndex;
            final x =
                left +
                groupWidth * visualIndex +
                groupWidth / 2 +
                (seriesIndex - (chart.series.length - 1) / 2) * barWidth -
                barWidth / 2;
            final y = yFor(value);
            buffer.write(
              '<rect x="$x" y="${math.min(y, baseline)}" width="$barWidth" height="${math.max(1, (baseline - y).abs())}" rx="${theme.charts.barRadius}" fill="#$color"/>',
            );
          }
        }
      } else {
        for (
          var seriesIndex = 0;
          seriesIndex < chart.series.length;
          seriesIndex++
        ) {
          final series = chart.series[seriesIndex];
          final color =
              series.color ??
              theme.charts.palette[seriesIndex % theme.charts.palette.length];
          final points = <String>[];
          for (var index = 0; index < series.points.length; index++) {
            final visualIndex = isRtl
                ? series.points.length - 1 - index
                : index;
            final x =
                left +
                (series.points.length == 1
                    ? plotWidth / 2
                    : plotWidth * visualIndex / (series.points.length - 1));
            points.add('$x,${yFor(series.points[index].value)}');
          }
          final path = points
              .asMap()
              .entries
              .map(
                (entry) =>
                    '${entry.key == 0 ? 'M' : 'L'} ${entry.value.replaceAll(',', ' ')}',
              )
              .join(' ');
          buffer.write(
            '<path d="$path" fill="none" stroke="#$color" stroke-width="${theme.charts.lineWidth}" stroke-linecap="round" stroke-linejoin="round"/>',
          );
          for (final point in points) {
            final coordinates = point.split(',');
            buffer.write(
              '<circle cx="${coordinates[0]}" cy="${coordinates[1]}" r="${theme.charts.pointRadius}" fill="#$color"/>',
            );
          }
        }
      }
    }
    buffer.write('</svg>');
    return buffer.toString();
  }

  PdfColor _pdfColor(String hex) {
    final value = int.parse(hex, radix: 16);
    return PdfColor(
      ((value >> 16) & 0xFF) / 255,
      ((value >> 8) & 0xFF) / 255,
      (value & 0xFF) / 255,
    );
  }

  DocumentFontWeight _pdfFontWeight(DocumentTextWeight weight) =>
      switch (weight) {
        DocumentTextWeight.thin => DocumentFontWeight.thin,
        DocumentTextWeight.extraLight => DocumentFontWeight.extraLight,
        DocumentTextWeight.light => DocumentFontWeight.light,
        DocumentTextWeight.regular => DocumentFontWeight.regular,
        DocumentTextWeight.medium => DocumentFontWeight.medium,
        DocumentTextWeight.semiBold => DocumentFontWeight.semiBold,
        DocumentTextWeight.bold => DocumentFontWeight.bold,
      };

  /// Central text gateway: all RTL and mixed-direction strings use the same
  /// Payv shaping pipeline, including table cells, metadata, headers, footers,
  /// metric cards, chart labels, signatures, QR captions and cover fields.
  /// LTR-only strings retain the PDF package's native text layout.
  pw.Widget _text(
    String text, {
    pw.TextStyle? style,
    pw.TextAlign? textAlign,
    pw.TextDirection? textDirection,
    bool? softWrap,
    int? maxLines,
    DocumentTextDirection direction = DocumentTextDirection.auto,
    DocumentFontWeight? fontWeight,
    DocumentBranding? branding,
  }) {
    final provider = textShapingProvider;
    final resolvedFontWeight =
        fontWeight ??
        (style?.fontWeight == pw.FontWeight.bold
            ? DocumentFontWeight.bold
            : DocumentFontWeight.regular);
    final requestedDirection = direction != DocumentTextDirection.auto
        ? direction
        : switch (textDirection) {
            pw.TextDirection.rtl => DocumentTextDirection.rightToLeft,
            pw.TextDirection.ltr => DocumentTextDirection.leftToRight,
            null => DocumentTextDirection.auto,
          };
    final containsRtl =
        requestedDirection == DocumentTextDirection.rightToLeft ||
        RegExp(r'[\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]').hasMatch(text);
    if (provider == null || !containsRtl) {
      final selectedFont = provider == null
          ? _brandingPdfFont(branding, resolvedFontWeight)
          : pdfFontFace(provider, resolvedFontWeight);
      final effectiveStyle = selectedFont == null
          ? style
          : (style ?? pw.TextStyle()).copyWith(
              font: selectedFont,
              // The selected OpenType face already carries its actual weight.
              // Prevent pdf/widgets from substituting a synthetic theme bold.
              fontWeight: pw.FontWeight.normal,
            );
      return pw.Text(
        text,
        style: effectiveStyle,
        textAlign: textAlign,
        textDirection: textDirection,
        softWrap: softWrap,
        maxLines: maxLines,
      );
    }

    return pw.LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints?.maxWidth;
        final fontSize = style?.fontSize ?? 10.0;
        final resolvedDirection = provider.resolveDirection(
          text,
          requested: requestedDirection,
        );
        final intrinsicWidth =
            provider
                .shapeLine(
                  text,
                  direction: resolvedDirection,
                  fontWeight: resolvedFontWeight,
                )
                .advance *
            fontSize /
            provider.fontFor(resolvedFontWeight).unitsPerEm;
        final width =
            availableWidth != null &&
                availableWidth.isFinite &&
                availableWidth > 0
            ? availableWidth
            : math.max(1.0, intrinsicWidth);
        final alignment = switch (textAlign) {
          pw.TextAlign.left => ShapedPdfTextAlignment.left,
          pw.TextAlign.right => ShapedPdfTextAlignment.right,
          pw.TextAlign.center => ShapedPdfTextAlignment.center,
          pw.TextAlign.end => ShapedPdfTextAlignment.end,
          _ => ShapedPdfTextAlignment.start,
        };
        return ShapedPdfParagraph(
          text: text,
          provider: provider,
          width: width,
          fontSize: fontSize,
          color: style?.color ?? PdfColors.black,
          direction: resolvedDirection,
          fontWeight: resolvedFontWeight,
          alignment: alignment,
        );
      },
    );
  }

  pw.Widget _paragraph(
    String text, {
    pw.TextStyle? style,
    pw.TextAlign? textAlign,
    DocumentTextDirection direction = DocumentTextDirection.auto,
    DocumentFontWeight? fontWeight,
    DocumentBranding? branding,
  }) => _text(
    text,
    style: style,
    textAlign: textAlign,
    direction: direction,
    fontWeight: fontWeight,
    branding: branding,
  );

  String _valueText(DocumentValue value) => switch (value) {
    DocumentTextValue(:final value) => value,
    DocumentIntegerValue(:final value) => value.toString(),
    DocumentDecimalValue(:final value) => value,
    DocumentDateTimeValue(:final displayValue) => displayValue,
    DocumentBooleanValue(:final value) => value.toString(),
  };
}
