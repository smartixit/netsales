import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  testWidgets(
    'Get.toNamed<dynamic> waits for the route and returns its popped result',
    (tester) async {
      dynamic result;

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: '/navigation-test',
          getPages: [
            GetPage<void>(
              name: '/navigation-test',
              page: () => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      result = await Get.toNamed<dynamic>(
                        '/navigation-result',
                      );
                    },
                    child: const Text('Open result page'),
                  ),
                ),
              ),
            ),
            GetPage<bool?>(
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
      expect(result, isNull);

      await tester.tap(find.text('Return saved'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
