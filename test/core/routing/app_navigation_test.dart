import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/core/routing/app_navigation.dart';

void main() {
  testWidgets(
    'typed navigation reads the result after the dynamic GetX route pops',
    (tester) async {
      bool? saved;

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: '/navigation-test',
          getPages: [
            GetPage(
              name: '/navigation-test',
              page: () => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      saved = await AppNavigation.toNamedResult<bool>(
                        '/navigation-result',
                      );
                    },
                    child: const Text('Open result page'),
                  ),
                ),
              ),
            ),
            GetPage(
              name: '/navigation-result',
              page: () => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => Get.back(result: true),
                    child: const Text('Return saved'),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open result page'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Return saved'));
      await tester.pumpAndSettle();

      expect(saved, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
