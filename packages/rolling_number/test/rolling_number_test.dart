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
  }) {
    return MaterialApp(
      home: RollingNumberScope(
        config: config,
        child: MediaQuery(
          data: mediaQuery ?? const MediaQueryData(),
          child: Scaffold(body: Center(child: child)),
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

    final digitBeforeUpdate = tester.getTopLeft(find.text('2')).dy;

    await tester.pumpWidget(host(const RollingNumber(value: '2')));
    await tester.pump(const Duration(milliseconds: 200));

    final digitDuringUpdate = tester.getTopLeft(find.text('2')).dy;
    expect(digitDuringUpdate, lessThan(digitBeforeUpdate));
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
}
