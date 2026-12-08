import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rolling_number/rolling_number.dart';

Finder semanticLabel(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);

void main() {
  Widget host(
    Widget child, {
    RollingNumberConfig config = const RollingNumberConfig(),
    MediaQueryData? mediaQuery,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    return MaterialApp(
      home: Directionality(
        textDirection: textDirection,
        child: RollingNumberScope(
          config: config,
          child: MediaQuery(
            data: mediaQuery ?? const MediaQueryData(),
            child: Scaffold(body: Center(child: child)),
          ),
        ),
      ),
    );
  }

  testWidgets('renders the initial formatted value without changing it', (
    tester,
  ) async {
    await tester.pumpWidget(host(const RollingNumber(value: '12,450.75 ر.ي')));

    expect(find.byType(RollingNumber), findsOneWidget);
    expect(semanticLabel('12,450.75 ر.ي'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
  });

  testWidgets('rolls a digit vertically when its value changes', (
    tester,
  ) async {
    await tester.pumpWidget(host(const RollingNumber(value: '1')));
    await tester.pump(const Duration(milliseconds: 500));

    final digitBeforeUpdate = tester.getTopLeft(find.text('1').first).dy;

    await tester.pumpWidget(host(const RollingNumber(value: '2')));
    await tester.pump(const Duration(milliseconds: 200));

    final digitDuringUpdate = tester.getTopLeft(find.text('1').first).dy;
    expect(digitDuringUpdate, lessThan(digitBeforeUpdate));
  });

  testWidgets('animates newly introduced leading digits from zero', (
    tester,
  ) async {
    await tester.pumpWidget(host(const RollingNumber(value: '0.00')));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.pumpWidget(host(const RollingNumber(value: '150.00')));
    final newLeadingDigit = find.descendant(
      of: find.byKey(const ValueKey<int>(4)),
      matching: find.text('1'),
    );
    final initialTop = tester.getTopLeft(newLeadingDigit).dy;

    await tester.pump(const Duration(milliseconds: 200));
    final animatedTop = tester.getTopLeft(newLeadingDigit).dy;

    expect(animatedTop, lessThan(initialTop));
    expect(semanticLabel('150.00'), findsOneWidget);
  });

  testWidgets('retains removed leading digits until they roll back to zero', (
    tester,
  ) async {
    await tester.pumpWidget(host(const RollingNumber(value: '150.00')));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.pumpWidget(host(const RollingNumber(value: '0.00')));

    // The former hundreds column keeps its old digit (1), then rolls down
    // toward zero while the reduced-width value is already displayed.
    final formerHundreds = find.byKey(const ValueKey<int>(4));
    final formerTens = find.byKey(const ValueKey<int>(3));
    final formerHundredsDigit = find.descendant(
      of: formerHundreds,
      matching: find.byKey(
        const ValueKey<String>('rolling-number-current-digit'),
      ),
    );
    final formerTensDigit = find.descendant(
      of: formerTens,
      matching: find.byKey(
        const ValueKey<String>('rolling-number-current-digit'),
      ),
    );
    expect(formerHundreds, findsOneWidget);
    expect(formerTens, findsOneWidget);
    expect(formerHundredsDigit, findsOneWidget);
    expect(formerTensDigit, findsOneWidget);
    final hundredsTopBeforeRoll = tester.getTopLeft(formerHundredsDigit).dy;
    final tensTopBeforeRoll = tester.getTopLeft(formerTensDigit).dy;

    await tester.pump(const Duration(milliseconds: 200));
    expect(formerHundreds, findsOneWidget);
    expect(formerTens, findsOneWidget);
    final hundredsTopDuringRoll = tester.getTopLeft(formerHundredsDigit).dy;
    final tensTopDuringRoll = tester.getTopLeft(formerTensDigit).dy;
    expect(hundredsTopDuringRoll, lessThan(hundredsTopBeforeRoll));
    expect(tensTopDuringRoll, lessThan(tensTopBeforeRoll));

    await tester.pumpAndSettle();
    expect(formerHundreds, findsNothing);
    expect(formerTens, findsNothing);
    expect(semanticLabel('0.00'), findsOneWidget);
  });

  testWidgets(
    'rolls five removed leading columns from 999999.99 back to zero',
    (tester) async {
      await tester.pumpWidget(host(const RollingNumber(value: '999999.99')));
      await tester.pump(const Duration(milliseconds: 500));

      await tester.pumpWidget(host(const RollingNumber(value: '0.00')));

      final removedColumns = <Finder>[
        find.byKey(const ValueKey<int>(7)),
        find.byKey(const ValueKey<int>(6)),
        find.byKey(const ValueKey<int>(5)),
        find.byKey(const ValueKey<int>(4)),
        find.byKey(const ValueKey<int>(3)),
      ];
      final originalTops = <double>[];

      for (final column in removedColumns) {
        expect(column, findsOneWidget);
        final currentDigit = find.descendant(
          of: column,
          matching: find.byKey(
            const ValueKey<String>('rolling-number-current-digit'),
          ),
        );
        expect(currentDigit, findsOneWidget);
        originalTops.add(tester.getTopLeft(currentDigit).dy);
      }

      await tester.pump(const Duration(milliseconds: 200));

      for (var index = 0; index < removedColumns.length; index++) {
        final currentDigit = find.descendant(
          of: removedColumns[index],
          matching: find.byKey(
            const ValueKey<String>('rolling-number-current-digit'),
          ),
        );
        expect(
          tester.getTopLeft(currentDigit).dy,
          lessThan(originalTops[index]),
        );
      }

      await tester.pumpAndSettle();
      for (final column in removedColumns) {
        expect(column, findsNothing);
      }
      expect(semanticLabel('0.00'), findsOneWidget);
    },
  );

  testWidgets('rolls a removed leading column from 10.00 back to zero', (
    tester,
  ) async {
    await tester.pumpWidget(host(const RollingNumber(value: '10.00')));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.pumpWidget(host(const RollingNumber(value: '0.00')));

    final formerTens = find.byKey(const ValueKey<int>(3));
    final formerTensDigit = find.descendant(
      of: formerTens,
      matching: find.byKey(
        const ValueKey<String>('rolling-number-current-digit'),
      ),
    );
    expect(formerTens, findsOneWidget);
    expect(formerTensDigit, findsOneWidget);
    final initialTop = tester.getTopLeft(formerTensDigit).dy;

    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.getTopLeft(formerTensDigit).dy, lessThan(initialTop));

    await tester.pumpAndSettle();
    expect(formerTens, findsNothing);
  });

  testWidgets('animates a single digit when returning from one to zero', (
    tester,
  ) async {
    await tester.pumpWidget(host(const RollingNumber(value: '1')));
    await tester.pump(const Duration(milliseconds: 500));

    final currentDigit = find.descendant(
      of: find.byKey(const ValueKey<int>(0)),
      matching: find.byKey(
        const ValueKey<String>('rolling-number-current-digit'),
      ),
    );
    final initialTop = tester.getTopLeft(currentDigit).dy;

    await tester.pumpWidget(host(const RollingNumber(value: '0')));
    await tester.pump(const Duration(milliseconds: 200));

    expect(tester.getTopLeft(currentDigit).dy, lessThan(initialTop));
  });

  testWidgets('updates the accessible value when the source string changes', (
    tester,
  ) async {
    await tester.pumpWidget(host(const RollingNumber(value: '9,999')));
    await tester.pumpWidget(host(const RollingNumber(value: '10,000')));

    expect(semanticLabel('10,000'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('10,000'), findsOneWidget);
  });

  testWidgets('supports Arabic-Indic and Eastern Arabic-Indic digits', (
    tester,
  ) async {
    await tester.pumpWidget(host(const RollingNumber(value: '١٢٬٣٤٥٫٦٧')));

    expect(semanticLabel('١٢٬٣٤٥٫٦٧'), findsOneWidget);

    await tester.pumpWidget(host(const RollingNumber(value: '۱۲٬۳۴۶٫۰۰')));
    await tester.pumpAndSettle();

    expect(semanticLabel('۱۲٬۳۴۶٫۰۰'), findsOneWidget);
  });

  testWidgets('keeps numeric separators ordered during RTL updates', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const RollingNumber(value: '٩٬٩٩٩٫٩٩ ر.ي'),
        textDirection: TextDirection.rtl,
      ),
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      host(
        const RollingNumber(value: '١٠٬٠٠٠٫٠٠ ر.ي'),
        textDirection: TextDirection.rtl,
      ),
    );
    await tester.pump(const Duration(milliseconds: 210));

    final richText = tester
        .widgetList<Text>(find.byType(Text))
        .firstWhere(
          (widget) =>
              widget.textSpan
                  ?.toPlainText(includePlaceholders: true)
                  .contains(String.fromCharCode(0x066C)) ??
              false,
        );
    final plainText = richText.textSpan!.toPlainText(includePlaceholders: true);
    final isolateStart = plainText.indexOf(String.fromCharCode(0x2066));
    final isolateEnd = plainText.indexOf(String.fromCharCode(0x2069));
    final thousandsSeparator = plainText.indexOf(String.fromCharCode(0x066C));
    final decimalSeparator = plainText.indexOf(String.fromCharCode(0x066B));

    expect(isolateStart, greaterThanOrEqualTo(0));
    expect(isolateEnd, greaterThan(isolateStart));
    expect(thousandsSeparator, greaterThan(isolateStart));
    expect(decimalSeparator, greaterThan(thousandsSeparator));
    expect(decimalSeparator, lessThan(isolateEnd));
    expect(semanticLabel('١٠٬٠٠٠٫٠٠ ر.ي'), findsOneWidget);
  });

  testWidgets('can be disabled globally and re-enabled locally', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const RollingNumber(value: '1,234'),
        config: const RollingNumberConfig(enabled: false),
      ),
    );

    expect(
      find.byWidgetPredicate(
        (widget) => widget is Text && widget.data == '1,234',
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(
      host(
        const RollingNumber(value: '1,234', enabled: true),
        config: const RollingNumberConfig(enabled: false),
      ),
    );

    expect(
      find.byWidgetPredicate(
        (widget) => widget is Text && widget.data == '1,234',
      ),
      findsNothing,
    );
  });

  testWidgets('reduced motion disables digit transitions', (tester) async {
    await tester.pumpWidget(
      host(
        const RollingNumber(value: '2,048'),
        mediaQuery: const MediaQueryData(disableAnimations: true),
      ),
    );

    expect(
      find.byWidgetPredicate(
        (widget) => widget is Text && widget.data == '2,048',
      ),
      findsOneWidget,
    );
  });

  testWidgets('leaves text without supported digits as a normal text value', (
    tester,
  ) async {
    await tester.pumpWidget(host(const RollingNumber(value: 'INV-REF')));

    expect(find.text('INV-REF'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Text && widget.data == 'INV-REF',
      ),
      findsOneWidget,
    );
  });

  testWidgets('rapid successive updates settle on the latest string', (
    tester,
  ) async {
    await tester.pumpWidget(host(const RollingNumber(value: '10,000')));
    await tester.pumpWidget(host(const RollingNumber(value: '10,020')));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pumpWidget(host(const RollingNumber(value: '9,875')));
    await tester.pumpAndSettle();

    expect(semanticLabel('9,875'), findsOneWidget);
  });

  testWidgets('renders a single digit in RTL with a non-zero layout box', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const RollingNumber(value: '1'),
        textDirection: TextDirection.rtl,
      ),
    );

    final digit = find.byKey(const ValueKey<int>(0));
    expect(digit, findsOneWidget);
    expect(find.descendant(of: digit, matching: find.text('1')), findsOneWidget);
    final size = tester.getSize(digit);
    expect(size.width, greaterThan(0));
    expect(size.height, greaterThan(0));
    expect(semanticLabel('1'), findsOneWidget);

    final richText = tester.widgetList<RichText>(find.byType(RichText)).first;
    final renderedSpan = richText.text.toPlainText(includePlaceholders: true);
    expect(renderedSpan, isNot(contains(String.fromCharCode(0x2066))));
    expect(renderedSpan, isNot(contains(String.fromCharCode(0x2069))));
  });

}
