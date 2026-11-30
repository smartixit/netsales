import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets(
    'confirmation waits for sheet dismissal before async cleanup and login navigation',
    (tester) async {
      final events = <String>[];
      final cleanupGate = Completer<void>();
      var cleanupStarted = false;
      var cleanupCompleted = false;
      final confirmationCompleted = Completer<void>();

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) => GetMaterialApp(
            initialRoute: '/home',
            getPages: [
              GetPage(
                name: '/home',
                page: () => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        unawaited(
                          CustomBottomSheet.showConfirmation<void>(
                            title: 'تسجيل الخروج',
                            message: 'تأكيد تسجيل الخروج؟',
                            confirmLabel: 'خروج',
                            isDestructive: true,
                            onConfirm: () async {
                              // Simulate the asynchronous local session/cache
                              // deletion that must finish before navigation.
                              cleanupStarted = true;
                              await cleanupGate.future;
                              cleanupCompleted = true;
                              events.add('cleanup');
                              await Get.offAllNamed<void>('/login');
                              events.add('login');
                            },
                          ).then((_) => confirmationCompleted.complete()),
                        );
                      },
                      child: const Text('Open confirmation'),
                    ),
                  ),
                ),
              ),
              GetPage(
                name: '/login',
                page: () => const Scaffold(
                  body: Center(child: Text('Login screen')),
                ),
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Open confirmation'));
      await tester.pumpAndSettle();

      expect(find.text('خروج'), findsOneWidget);
      await tester.tap(find.text('خروج'));

      // Finish the bottom-sheet reverse transition first. The cleanup callback
      // is only released after Get.bottomSheet's Future completes.
      await tester.pumpAndSettle();
      expect(cleanupStarted, isTrue);
      expect(cleanupCompleted, isFalse);
      expect(find.text('Login screen'), findsNothing);

      cleanupGate.complete();
      await tester.pump();
      await confirmationCompleted.future;
      await tester.pumpAndSettle();

      expect(cleanupCompleted, isTrue);
      expect(events, ['cleanup', 'login']);
      expect(find.text('Login screen'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
