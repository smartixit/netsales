import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:netsales/core/routing/app_pages.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/package_info_service.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/about_developer/presentation/controllers/about_developer_controller.dart';
import 'package:netsales/features/about_developer/presentation/screens/about_developer_screen.dart';
import 'package:netsales/features/about_developer/presentation/screens/privacy_policy_screen.dart';
import 'package:netsales/features/about_developer/presentation/screens/terms_and_licenses_screen.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
    Get.put<PackageInfoService>(PackageInfoService.instance);
  });

  tearDown(Get.reset);

  Widget buildApp({required Widget home, Size size = const Size(390, 844)}) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (_, _) => GetMaterialApp(
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        locale: const Locale('ar'),
        getPages: AppPages.routes,
        home: MediaQuery(
          data: MediaQueryData(size: size),
          child: home,
        ),
      ),
    );
  }

  testWidgets(
    'AboutDeveloperScreen renders Smartix Technology Solutions and PackageInfoService metadata without overflow on compact 320px width',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      Get.put<AboutDeveloperController>(AboutDeveloperController());

      await tester.pumpWidget(
        buildApp(home: const AboutDeveloperScreen(), size: const Size(320, 844)),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.text('Smartix Technology Solutions'), findsOneWidget);
      expect(find.text(PackageInfoService.to.displayVersion), findsOneWidget);
      expect(find.text(PackageInfoService.to.packageName), findsOneWidget);
      expect(find.text('لماذا NetSales؟'), findsOneWidget);
      expect(find.text('سياسة الخصوصية'), findsOneWidget);
      expect(find.text('الشروط والتراخيص'), findsOneWidget);
    },
  );

  testWidgets('AboutDeveloperScreen switches interactive value tabs', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    Get.put<AboutDeveloperController>(AboutDeveloperController());

    await tester.pumpWidget(buildApp(home: const AboutDeveloperScreen()));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('دقة ووضوح في كل عملية'), findsOneWidget);

    await tester.ensureVisible(find.text('الدعم والجودة'));
    await tester.tap(find.text('الدعم والجودة'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('حماية وخصوصية عالية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('PrivacyPolicyScreen and TermsAndLicensesScreen render cleanly', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    Get.put<AboutDeveloperController>(AboutDeveloperController());

    await tester.pumpWidget(buildApp(home: const PrivacyPolicyScreen()));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('سياسة الخصوصية'), findsWidgets);
    expect(find.text('1. البيانات التي يتم جمعها'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(buildApp(home: const TermsAndLicensesScreen()));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('الشروط والتراخيص'), findsWidgets);
    expect(find.text('استعراض تراخيص المكونات البرمجية'), findsOneWidget);
    expect(tester.takeException(), isNull);

    expect(
      AppPages.routes.any((p) => p.name == AppRoutes.aboutDeveloper),
      isTrue,
    );
    expect(
      AppPages.routes.any((p) => p.name == AppRoutes.privacyPolicy),
      isTrue,
    );
    expect(
      AppPages.routes.any((p) => p.name == AppRoutes.termsAndLicenses),
      isTrue,
    );
  });

  test('AboutDeveloperController formats copyright years dynamically', () {
    final controller = AboutDeveloperController();
    expect(
      controller.formatCopyrightYears(now: DateTime(2026, 12, 8)),
      '2026',
    );
    expect(
      controller.formatCopyrightYears(now: DateTime(2028, 5, 1)),
      '2026 - 2028',
    );
  });
}
