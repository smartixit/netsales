import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/features/commercial/presentation/widgets/forms/commercial_entity_form_scroll_view.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';

void main() {
  testWidgets(
    'Commercial form owns one scroll viewport and consumes Scaffold padding',
    (tester) async {
      tester.view.physicalSize = const Size(750, 1624);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const contentKey = ValueKey<String>('commercial-form-content');

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) => MaterialApp(
            theme: ThemeData(useMaterial3: true),
            home: CustomAppScaffold(
              appBarTitle: 'Commercial form',
              showBackButton: false,
              useSurfaceMesh: false,
              maxWidth: 680,
              applyDefaultContentPadding: true,
              body: CommercialEntityFormScrollView(
                child: SizedBox(
                  key: contentKey,
                  height: 1200,
                  child: const ColoredBox(color: Colors.red),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(find.byType(ListView), findsOneWidget);
      expect(tester.takeException(), isNull);

      final listView = tester.widget<ListView>(find.byType(ListView));
      expect(
        listView.padding!.resolve(TextDirection.ltr).top,
        AppSpacing.appBarHeight + AppSpacing.md,
      );

      final beforeScroll = tester.getRect(find.byKey(contentKey));
      await tester.drag(find.byType(ListView), const Offset(0, -420));
      await tester.pumpAndSettle();
      final afterScroll = tester.getRect(find.byKey(contentKey));

      expect(afterScroll.top, lessThan(beforeScroll.top));
      expect(tester.takeException(), isNull);
    },
  );
}
