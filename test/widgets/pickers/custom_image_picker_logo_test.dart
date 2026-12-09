import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/pickers/custom_image_picker.dart';

Widget _harness(ValueNotifier<String?> existingLogo) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, child) => MaterialApp(
      theme: AppThemes.light,
      home: Scaffold(
        body: ValueListenableBuilder<String?>(
          valueListenable: existingLogo,
          builder: (context, logoUrl, child) => CustomImagePicker.logo(
            existingImageUrl: logoUrl,
            onImageRemoved: () => existingLogo.value = null,
            label: 'شعار الشبكة',
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows and handles removal for an existing remote logo', (
    tester,
  ) async {
    final existingLogo = ValueNotifier<String?>(
      'https://example.com/network-logo.png',
    );
    addTearDown(existingLogo.dispose);

    await tester.pumpWidget(_harness(existingLogo));
    await tester.pump();

    expect(find.byTooltip('حذف الشعار'), findsOneWidget);
    expect(find.text('الشعار الحالي'), findsOneWidget);

    await tester.tap(find.byTooltip('حذف الشعار'));
    await tester.pump();

    expect(existingLogo.value, isNull);
    expect(find.byTooltip('حذف الشعار'), findsNothing);
    expect(find.text('انقر لرفع الشعار'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not offer logo removal when no image is set', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) => MaterialApp(
          theme: AppThemes.light,
          home: const Scaffold(
            body: CustomImagePicker.logo(label: 'شعار الشبكة'),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byTooltip('حذف الشعار'), findsNothing);
    expect(find.text('انقر لرفع الشعار'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
