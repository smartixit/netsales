import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/images/custom_cached_image.dart';

Widget _testApp(Widget child) {
  return MaterialApp(
    theme: AppThemes.light,
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('CustomCachedImage layout constraints', () {
    testWidgets('fills bounded parent space when dimensions are omitted', (
      tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          SizedBox(
            width: 168,
            height: 92,
            child: Container(
              alignment: Alignment.center,
              child: const CustomCachedImage(
                url: 'https://example.com/profile.png',
              ),
            ),
          ),
        ),
      );

      final image = tester.widget<CachedNetworkImage>(
        find.byType(CachedNetworkImage),
      );

      expect(image.width, 168);
      expect(image.height, 92);
      expect(image.fit, BoxFit.cover);
      expect(tester.getSize(find.byType(CustomCachedImage)), const Size(168, 92));
    });

    testWidgets('respects explicit dimensions inside a larger parent', (
      tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          SizedBox(
            width: 168,
            height: 92,
            child: Align(
              child: CustomCachedImage(
                url: 'https://example.com/profile.png',
                width: 48,
                height: 48,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      );

      final image = tester.widget<CachedNetworkImage>(
        find.byType(CachedNetworkImage),
      );

      expect(image.width, 48);
      expect(image.height, 48);
      expect(image.fit, BoxFit.contain);
      expect(tester.getSize(find.byType(CustomCachedImage)), const Size(48, 48));
    });

    testWidgets('does not invent a size for an unbounded axis', (tester) async {
      await tester.pumpWidget(
        _testApp(
          UnconstrainedBox(
            constrainedAxis: Axis.horizontal,
            child: SizedBox(
              width: 120,
              child: const CustomCachedImage(
                url: 'https://example.com/profile.png',
              ),
            ),
          ),
        ),
      );

      final image = tester.widget<CachedNetworkImage>(
        find.byType(CachedNetworkImage),
      );

      expect(image.width, 120);
      expect(image.height, isNull);
    });

    testWidgets('keeps the fallback in the same bounded display area', (
      tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          SizedBox(
            width: 168,
            height: 92,
            child: Container(
              alignment: Alignment.center,
              child: const CustomCachedImage(
                url: null,
                fallback: ColoredBox(color: Colors.red),
              ),
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(CustomCachedImage)),
        const Size(168, 92),
      );
      expect(find.byType(ColoredBox), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
