import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/enums/network_status.dart';
import 'package:netsales/core/enums/pos_status.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_card.dart';

void main() {
  // سطح الاختبار الافتراضي 800×600 بينما ScreenUtilInit مضبوط على تصميم
  // 375×812، فيتضخّم كل مقياس `.sp`/`.w` بنحو 2.13× ويصبح القياس مضلّلاً.
  // تثبيت سطح هاتف فعلي يجعل معامل التحجيم 1.0 ويقيس التخطيط الحقيقي.
  void usePhoneSurface(WidgetTester tester, {double width = 375}) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 812);
    addTearDown(tester.view.reset);
  }

  Widget harness(Widget child, {double width = 375}) => ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, _) => MaterialApp(theme: AppThemes.light, darkTheme: AppThemes.dark,
      home: Scaffold(body: SizedBox(width: width, child: SingleChildScrollView(child: child)))),
  );
  testWidgets('shows network identity and details once', (tester) async {
    usePhoneSurface(tester);
    var tapped = false;
    await tester.pumpWidget(harness(CommercialEntityCard(
      displayName: 'الشبكة المركزية', reference: 'NET-2026-0001', logoUrl: null,
      ownerName: 'محمد أحمد', phone: '771234567', location: 'تعز - المظفر',
      status: EnumPresentationRegistry.resolveNetworkStatus(NetworkStatus.active),
      isArchived: false, isRestoring: false, onTap: () => tapped = true,
    )));
    await tester.pumpAndSettle();
    expect(find.text('الشبكة المركزية'), findsOneWidget);
    expect(find.text('NET-2026-0001'), findsOneWidget);
    expect(find.text('المالك: محمد أحمد'), findsOneWidget);
    await tester.tap(find.text('الشبكة المركزية'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
    expect(tester.takeException(), isNull);
  });
  testWidgets('archived POS has a distinct archive badge and restore action', (tester) async {
    usePhoneSurface(tester);
    var restored = false;
    await tester.pumpWidget(harness(CommercialEntityCard(
      displayName: 'نقطة الأمل', reference: 'POS-2026-0010', logoUrl: null,
      ownerName: 'سالم علي', phone: '772222222', location: 'إب - الظهار',
      status: EnumPresentationRegistry.resolvePosStatus(PosStatus.inactive),
      isArchived: true, isRestoring: false, onRestore: () => restored = true,
    )));
    await tester.pumpAndSettle();
    expect(find.text('ضمن الأرشيف'), findsOneWidget);
    expect(find.text('غير مفعّل'), findsOneWidget);
    await tester.tap(find.text('استعادة'));
    await tester.pumpAndSettle();
    expect(restored, isTrue);
    expect(tester.takeException(), isNull);
  });
  for (final width in [320.0, 360.0, 375.0, 430.0]) {
    testWidgets('layout safe at phone width', (tester) async {
      usePhoneSurface(tester, width: width);
      await tester.pumpWidget(harness(CommercialEntityCard(
        displayName: 'نقطة بيع ذات اسم طويل لاختبار المساحة',
        reference: 'POS-2026-REFERENCE-LONG-000001', logoUrl: null,
        ownerName: 'اسم مالك نقطة البيع', phone: '772222222',
        location: 'تعز - المظفر - شارع جمال',
        status: EnumPresentationRegistry.resolvePosStatus(PosStatus.active),
        isArchived: false, isRestoring: false, onTap: () {},
      ), width: width));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
