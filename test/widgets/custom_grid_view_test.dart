import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_feature_colors.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/actions/custom_feature_action.dart';
import 'package:netsales/widgets/layouts/custom_grid_view.dart';

void main() {
  Widget buildTestApp({
    required Widget child,
    Size size = const Size(400, 800),
  }) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, _) => MaterialApp(
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        home: MediaQuery(
          data: MediaQueryData(size: size),
          child: Scaffold(body: SizedBox.expand(child: child)),
        ),
      ),
    );
  }

  group('CustomGridView', () {
    testWidgets('calculates columns from the actual available width', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 800));
      await tester.pumpWidget(
        buildTestApp(
          child: CustomGridView<int>(
            items: List.generate(8, (index) => index),
            minItemWidth: 148,
            maxItemWidth: 220,
            crossAxisSpacing: 12,
            itemBuilder: (context, item, index) =>
                SizedBox(key: ValueKey(item), child: Text('$item')),
          ),
        ),
      );
      expect(
        (tester.widget<GridView>(find.byType(GridView)).gridDelegate
                as SliverGridDelegateWithFixedCrossAxisCount)
            .crossAxisCount,
        2,
      );

      await tester.binding.setSurfaceSize(const Size(600, 800));
      await tester.pumpWidget(
        buildTestApp(
          child: CustomGridView<int>(
            items: List.generate(8, (index) => index),
            minItemWidth: 148,
            maxItemWidth: 220,
            crossAxisSpacing: 12,
            itemBuilder: (context, item, index) => Text('$item'),
          ),
        ),
      );
      expect(
        (tester.widget<GridView>(find.byType(GridView)).gridDelegate
                as SliverGridDelegateWithFixedCrossAxisCount)
            .crossAxisCount,
        3,
      );

      await tester.binding.setSurfaceSize(const Size(900, 800));
      await tester.pumpWidget(
        buildTestApp(
          child: CustomGridView<int>(
            items: List.generate(8, (index) => index),
            minItemWidth: 148,
            maxItemWidth: 220,
            crossAxisSpacing: 12,
            itemBuilder: (context, item, index) => Text('$item'),
          ),
        ),
      );
      expect(
        (tester.widget<GridView>(find.byType(GridView)).gridDelegate
                as SliverGridDelegateWithFixedCrossAxisCount)
            .crossAxisCount,
        4,
      );

      await tester.binding.setSurfaceSize(null);
    });

    testWidgets('uses the constrained parent width instead of screen width', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(900, 800));
      await tester.pumpWidget(
        buildTestApp(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 340,
              height: 700,
              child: CustomGridView<int>(
                items: List.generate(5, (index) => index),
                minItemWidth: 148,
                maxItemWidth: 240,
                itemBuilder: (context, item, index) => Text('$item'),
              ),
            ),
          ),
        ),
      );

      final delegate = tester.widget<GridView>(
        find.byType(GridView),
      ).gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 2);
      await tester.binding.setSurfaceSize(null);
    });

    testWidgets('caps rendered item width when a wide grid has few items', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(900, 800));
      double? renderedItemWidth;

      await tester.pumpWidget(
        buildTestApp(
          child: CustomGridView<int>(
            items: const [1, 2],
            minItemWidth: 148,
            maxItemWidth: 220,
            itemBuilder: (context, item, index) => LayoutBuilder(
              builder: (context, constraints) {
                renderedItemWidth = constraints.maxWidth;
                return Text('$item');
              },
            ),
          ),
        ),
      );

      expect(renderedItemWidth, 220);
      await tester.binding.setSurfaceSize(null);
    });

    testWidgets('supports arbitrary widget types and an empty state', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          child: CustomGridView<String>(
            items: const ['first', 'second'],
            itemBuilder: (context, item, index) => Chip(label: Text(item)),
          ),
        ),
      );
      expect(find.byType(Chip), findsNWidgets(2));

      await tester.pumpWidget(
        buildTestApp(
          child: CustomGridView<String>(
            items: const [],
            itemBuilder: (context, item, index) => Text(item),
            emptyBuilder: (_) => const Text('No items'),
          ),
        ),
      );
      expect(find.text('No items'), findsOneWidget);
    });
  });

  group('CustomFeatureAction', () {
    testWidgets('provides a stable palette color and responds to taps', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        buildTestApp(
          child: CustomFeatureAction.grid(
            title: 'إدارة الباقات',
            icon: Icons.inventory_2_outlined,
            colorIndex: 3,
            onPressed: () => tapped = true,
          ),
        ),
      );

      expect(AppFeatureColors.at(3), AppFeatureColors.green);
      await tester.tap(find.text('إدارة الباقات'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('renders the feature action as a tinted glass surface', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          child: CustomFeatureAction.grid(
            title: 'إدارة الباقات',
            icon: Icons.inventory_2_outlined,
            colorIndex: 3,
            onPressed: () {},
          ),
        ),
      );

      expect(find.byType(ClipRRect), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);

      final surface = tester.widgetList<Container>(find.byType(Container)).where(
        (container) =>
            container.decoration is BoxDecoration &&
            (container.decoration! as BoxDecoration).gradient != null,
      );
      expect(surface, isNotEmpty);

      final decoration = surface.first.decoration! as BoxDecoration;
      expect(decoration.border, isA<Border>());
      expect(decoration.gradient, isA<LinearGradient>());
    });

    testWidgets('wide variant supports a description', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          child: CustomFeatureAction.wide(
            title: 'إدارة الفواتير',
            description: 'عرض ومتابعة الفواتير',
            icon: Icons.receipt_long_outlined,
            onPressed: () {},
          ),
        ),
      );
      expect(find.text('عرض ومتابعة الفواتير'), findsOneWidget);
    });
  });
}
