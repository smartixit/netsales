import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_feature_colors.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/workspace/presentation/widgets/workspace_function_access_section.dart';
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

  SliverGridDelegateWithFixedCrossAxisCount gridDelegate(WidgetTester tester) {
    return tester.widget<GridView>(find.byType(GridView)).gridDelegate
        as SliverGridDelegateWithFixedCrossAxisCount;
  }

  group('CustomGridView', () {
    testWidgets('uses compact responsive defaults across available widths', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 800));
      await tester.pumpWidget(
        buildTestApp(
          child: CustomGridView<int>(
            items: List.generate(8, (index) => index),
            itemBuilder: (context, item, index) =>
                SizedBox(key: ValueKey(item), child: Text('$item')),
          ),
        ),
      );
      expect(gridDelegate(tester).crossAxisCount, 3);
      expect(gridDelegate(tester).mainAxisExtent, 104);

      await tester.binding.setSurfaceSize(const Size(600, 800));
      await tester.pumpWidget(
        buildTestApp(
          child: CustomGridView<int>(
            items: List.generate(8, (index) => index),
            itemBuilder: (context, item, index) => Text('$item'),
          ),
        ),
      );
      expect(gridDelegate(tester).crossAxisCount, 5);

      await tester.binding.setSurfaceSize(const Size(900, 800));
      await tester.pumpWidget(
        buildTestApp(
          child: CustomGridView<int>(
            items: List.generate(8, (index) => index),
            itemBuilder: (context, item, index) => Text('$item'),
          ),
        ),
      );
      expect(gridDelegate(tester).crossAxisCount, 7);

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
                itemBuilder: (context, item, index) => Text('$item'),
              ),
            ),
          ),
        ),
      );

      expect(gridDelegate(tester).crossAxisCount, 3);
      await tester.binding.setSurfaceSize(null);
    });

    testWidgets('caps rendered item width and keeps tile height compact', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(900, 800));
      double? renderedItemWidth;
      double? renderedItemHeight;

      await tester.pumpWidget(
        buildTestApp(
          child: CustomGridView<int>(
            items: const [1, 2],
            itemBuilder: (context, item, index) => LayoutBuilder(
              builder: (context, constraints) {
                renderedItemWidth = constraints.maxWidth;
                renderedItemHeight = constraints.maxHeight;
                return Text('$item');
              },
            ),
          ),
        ),
      );

      expect(renderedItemWidth, 120);
      expect(renderedItemHeight, 104);
      await tester.binding.setSurfaceSize(null);
    });

    testWidgets('centers two items as a compact group without spreading', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(900, 800));
      await tester.pumpWidget(
        buildTestApp(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: CustomGridView<int>(
              items: const [1, 2],
              itemBuilder: (context, item, index) => Container(
                key: ValueKey(item),
                height: 104,
                color: Colors.blue,
              ),
            ),
          ),
        ),
      );

      final gridRect = tester.getRect(find.byType(GridView));
      expect(gridRect.width, 252);
      expect(gridRect.right, 900);

      final firstItemRect = tester.getRect(find.byKey(const ValueKey(1)));
      final secondItemRect = tester.getRect(find.byKey(const ValueKey(2)));
      final itemGap = firstItemRect.left >= secondItemRect.right
          ? firstItemRect.left - secondItemRect.right
          : secondItemRect.left - firstItemRect.right;
      expect(itemGap, 12);
      expect(tester.takeException(), isNull);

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

  group('WorkspaceFunctionAccessSection', () {
    testWidgets('uses one responsive grid with compact glass action cards', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 800));
      await tester.pumpWidget(
        buildTestApp(
          size: const Size(320, 800),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 272,
              child: WorkspaceFunctionAccessSection(
                title: 'إدارة مساحة العمل',
                subtitle: 'فريق العمل والتقارير التشغيلية.',
                items: [
                  WorkspaceFunctionAccessItem(
                    title: 'فريق العمل',
                    icon: Icons.groups_outlined,
                    onTap: () {},
                  ),
                  WorkspaceFunctionAccessItem(
                    title: 'التقارير',
                    icon: Icons.analytics_outlined,
                    onTap: () {},
                  ),
                  WorkspaceFunctionAccessItem(
                    title: 'الشبكات',
                    icon: Icons.hub_outlined,
                    onTap: () {},
                  ),
                  WorkspaceFunctionAccessItem(
                    title: 'الفوترة',
                    icon: Icons.account_balance_wallet_outlined,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.byType(GridView), findsOneWidget);
      expect(gridDelegate(tester).crossAxisCount, 3);
      expect(gridDelegate(tester).mainAxisExtent, 104);
      expect(find.byType(ClipRRect), findsNWidgets(4));

      final firstCardSize = tester.getSize(find.byType(ClipRRect).first);
      expect(firstCardSize.width, lessThanOrEqualTo(120));
      expect(firstCardSize.height, lessThanOrEqualTo(104));
      expect(firstCardSize.height, greaterThan(80));
      expect(tester.takeException(), isNull);

      await tester.binding.setSurfaceSize(null);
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

      final surface = tester
          .widgetList<Container>(find.byType(Container))
          .where(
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
