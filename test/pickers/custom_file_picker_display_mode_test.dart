import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/pickers/custom_file_picker.dart';

void main() {
  testWidgets('button display mode renders a compact add action', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, _) => MaterialApp(
          theme: AppThemes.light,
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: CustomFilePicker(
                maxFiles: 3,
                displayMode: FilePickerDisplayMode.button,
                hint: 'صور الإيصالات أو المستندات',
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('إضافة مرفق'), findsOneWidget);
    expect(find.text('صور الإيصالات أو المستندات'), findsOneWidget);
    expect(find.text('اضغط لإضافة مرفق'), findsNothing);
  });
}
