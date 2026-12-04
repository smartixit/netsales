import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/widgets/document_details/custom_document_audit_section.dart';

void main() {
  Widget buildTestableWidget(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, _) => MaterialApp(
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
  }

  testWidgets('matches detail-section structure and toggles audit rows', (
    tester,
  ) async {
    var expanded = false;

    await tester.pumpWidget(
      buildTestableWidget(
        StatefulBuilder(
          builder: (context, setState) => CustomDocumentAuditSection(
            entries: const [
              CustomDocumentAuditEntry(
                label: 'تاريخ الإنشاء في النظام',
                value: '2026/12/04 10:30',
                icon: Icons.calendar_today_outlined,
              ),
              CustomDocumentAuditEntry(
                label: 'آخر تحديث',
                value: '2026/12/04 11:15',
                icon: Icons.update_rounded,
              ),
            ],
            isExpanded: expanded,
            onToggle: () => setState(() => expanded = !expanded),
          ),
        ),
      ),
    );

    expect(find.text('سجل التواريخ والتدقيق'), findsOneWidget);
    expect(find.text('تاريخ الإنشاء في النظام'), findsNothing);

    await tester.tap(find.text('سجل التواريخ والتدقيق'));
    await tester.pumpAndSettle();

    expect(find.text('تاريخ الإنشاء في النظام'), findsOneWidget);
    expect(find.text('آخر تحديث'), findsOneWidget);
    expect(find.text('2026/12/04 10:30'), findsOneWidget);

    await tester.tap(find.text('سجل التواريخ والتدقيق'));
    await tester.pumpAndSettle();

    expect(find.text('تاريخ الإنشاء في النظام'), findsNothing);
  });

  testWidgets('renders nothing when there are no audit entries', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestableWidget(
        const CustomDocumentAuditSection(
          entries: [],
          isExpanded: false,
          onToggle: _noop,
        ),
      ),
    );

    expect(find.byType(CustomDocumentAuditSection), findsOneWidget);
    expect(find.text('سجل التواريخ والتدقيق'), findsNothing);
  });
}

void _noop() {}
