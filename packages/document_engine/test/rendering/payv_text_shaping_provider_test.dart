import 'package:document_engine/document_engine.dart';
import 'package:document_engine/document_engine_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:payv/payv.dart' as payv;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PayvTextShapingProvider provider;

  setUpAll(() async {
    final fontBytes = await loadDocumentEngineArabicFont();
    provider = PayvTextShapingProvider(fontBytes, languageTag: 'ar-YE');
  });

  test(
    'loads and selects all seven supplied IBM Arabic font weights',
    () async {
      final faces = await loadDocumentEngineFontFaces(
        regularAssetPath: 'assets/fonts/IBM-Regular.ttf',
        thinAssetPath: 'assets/fonts/IBM-Thin.ttf',
        extraLightAssetPath: 'assets/fonts/IBM-ExtraLight.ttf',
        lightAssetPath: 'assets/fonts/IBM-Light.ttf',
        mediumAssetPath: 'assets/fonts/IBM-Medium.ttf',
        semiBoldAssetPath: 'assets/fonts/IBM-SemiBold.ttf',
        boldAssetPath: 'assets/fonts/IBM-Bold.ttf',
      );

      expect(faces.keys, containsAll(DocumentFontWeight.values));

      final family = PayvTextShapingProvider(
        faces[DocumentFontWeight.regular]!,
        languageTag: 'ar-YE',
        thinFontBytes: faces[DocumentFontWeight.thin],
        extraLightFontBytes: faces[DocumentFontWeight.extraLight],
        lightFontBytes: faces[DocumentFontWeight.light],
        mediumFontBytes: faces[DocumentFontWeight.medium],
        semiBoldFontBytes: faces[DocumentFontWeight.semiBold],
        boldFontBytes: faces[DocumentFontWeight.bold],
      );

      final selectedFaces = [
        for (final weight in DocumentFontWeight.values) family.fontFor(weight),
      ];
      for (var left = 0; left < selectedFaces.length; left++) {
        for (var right = left + 1; right < selectedFaces.length; right++) {
          expect(
            identical(selectedFaces[left], selectedFaces[right]),
            isFalse,
            reason: 'Each semantic weight must use its own supplied font face.',
          );
        }
      }

      for (final weight in DocumentFontWeight.values) {
        final shaped = family.shapeLine(
          'فاتورة مبيعات NetSales',
          direction: DocumentTextDirection.rightToLeft,
          fontWeight: weight,
        );
        expect(shaped.visualRuns, isNotEmpty, reason: weight.name);
        expect(shaped.advance, greaterThan(0), reason: weight.name);
      }
    },
  );

  test('resolves paragraph base direction before wrapping', () {
    expect(
      provider.resolveDirection('فاتورة INV-2026/0017'),
      DocumentTextDirection.rightToLeft,
    );
    expect(
      provider.resolveDirection('Invoice INV-2026/0017'),
      DocumentTextDirection.leftToRight,
    );
    expect(
      provider.resolveDirection('INV-2026/0017 فاتورة'),
      DocumentTextDirection.leftToRight,
    );
  });

  test('shapes connected Arabic letters into non-empty vector glyphs', () {
    final line = provider.shapeLine(
      'مرحبا بكم في نظام NetSales',
      direction: DocumentTextDirection.rightToLeft,
    );

    expect(line.isRightToLeft, isTrue);
    final visualRuns = line.visualRuns;
    expect(visualRuns, isNotEmpty);
    final glyphs = visualRuns.expand((run) => run.glyphs);
    expect(glyphs, isNotEmpty);
    expect(line.advance, greaterThan(0));

    // Whitespace glyphs may legitimately have no outline. Validate the
    // outlines that are present, and ensure shaping produced drawable glyphs.
    final outlinedGlyphs = glyphs.where((glyph) => glyph.outline != null);
    expect(outlinedGlyphs, isNotEmpty);
    expect(
      outlinedGlyphs.every((glyph) => glyph.outline?.isNotEmpty ?? false),
      isTrue,
    );
  });

  test('resolves mixed Arabic, Latin identifiers and currency direction', () {
    final line = provider.shapeLine(
      'رقم الفاتورة INV-2026/0017 — الإجمالي: YER 1,250.50',
      direction: DocumentTextDirection.rightToLeft,
    );

    expect(line.isRightToLeft, isTrue);
    expect(
      line.visualRuns.map((run) => run.direction).toSet(),
      containsAll({
        // The paragraph is RTL while embedded Latin and numeric runs remain LTR.
        payv.TextDirection.rtl,
        payv.TextDirection.ltr,
      }),
    );
  });

  test('resolves Unicode LTR isolates around phone and UUID values', () {
    final line = provider.shapeLine(
      'الهاتف: \u2066+967 777 123 456\u2069 — المعرف: '
      '\u2066550e8400-e29b-41d4-a716-446655440000\u2069',
      direction: DocumentTextDirection.rightToLeft,
    );

    expect(line.isRightToLeft, isTrue);
    expect(line.visualRuns, isNotEmpty);
  });

  test('keeps Arabic-Indic and Western digit glyphs in a mixed line', () {
    final line = provider.shapeLine(
      'الإجمالي: ١٬٢٥٠٫٥٠ YER / USD 1,250.50',
      direction: DocumentTextDirection.rightToLeft,
    );

    final glyphs = line.visualRuns.expand((run) => run.glyphs);
    expect(glyphs, isNotEmpty);
    expect(glyphs.every((glyph) => glyph.glyphId > 0), isTrue);
  });

  test('shapes Arabic yaa and alif maqsura in all tested word positions', () {
    // U+064A ARABIC LETTER YEH and U+0649 ARABIC LETTER ALEF MAKSURA
    // must both resolve to drawable glyphs in the supplied Arabic font.
    final cases = <({String text, int codepoint, String label})>[
      (text: 'ي', codepoint: 0x064A, label: 'yaa isolated'),
      (text: 'يمن', codepoint: 0x064A, label: 'yaa initial'),
      (text: 'بيئة', codepoint: 0x064A, label: 'yaa medial'),
      (text: 'علي', codepoint: 0x064A, label: 'yaa final'),
      (text: 'ى', codepoint: 0x0649, label: 'alif maqsura isolated'),
      (text: 'مصطفى', codepoint: 0x0649, label: 'alif maqsura final'),
      (text: 'هدى', codepoint: 0x0649, label: 'alif maqsura final in huda'),
      (text: 'على', codepoint: 0x0649, label: 'alif maqsura final in ala'),
    ];

    for (final sample in cases) {
      final line = provider.shapeLine(
        sample.text,
        direction: DocumentTextDirection.rightToLeft,
      );
      final glyphs = line.visualRuns.expand((run) => run.glyphs).toList();
      final matchingGlyphs = glyphs
          .where((glyph) => glyph.sourceCodepoints.contains(sample.codepoint))
          .toList();

      expect(line.isRightToLeft, isTrue, reason: sample.label);
      expect(matchingGlyphs, isNotEmpty, reason: sample.label);
      expect(
        matchingGlyphs.every(
          (glyph) => glyph.glyphId > 0 && (glyph.outline?.isNotEmpty ?? false),
        ),
        isTrue,
        reason: '${sample.label} must map to a non-empty drawable glyph.',
      );
    }
  });

  test('keeps missing glyphs strict unless a fallback is configured', () {
    expect(
      () => provider.shapeLine(
        'فاتورة ♡',
        direction: DocumentTextDirection.rightToLeft,
      ),
      throwsA(
        isA<DocumentTextGlyphMissingException>().having(
          (error) => error.codepoint,
          'codepoint',
          0x2661,
        ),
      ),
    );
  });

  test(
    'uses the configured visible fallback and retains the source symbol',
    () async {
      final fallbackProvider = PayvTextShapingProvider(
        await loadDocumentEngineArabicFont(),
        languageTag: 'ar-YE',
        missingGlyphFallbackCodePoint: 0x003F,
      );
      final line = fallbackProvider.shapeLine(
        'فاتورة ♡',
        direction: DocumentTextDirection.rightToLeft,
      );
      final symbolGlyphs = line.visualRuns
          .expand((run) => run.glyphs)
          .where((glyph) => glyph.sourceCodepoints.contains(0x2661))
          .toList(growable: false);

      expect(line.isRightToLeft, isTrue);
      expect(symbolGlyphs, hasLength(1));
      expect(symbolGlyphs.single.sourceCodepoint, 0x2661);
      expect(symbolGlyphs.single.glyphId, greaterThan(0));
      expect(symbolGlyphs.single.outline?.isNotEmpty, isTrue);
    },
  );

  test('rejects paragraph separators in the single-line shaping contract', () {
    expect(
      () => provider.shapeLine('السطر الأول\nالسطر الثاني'),
      throwsArgumentError,
    );
  });
}
