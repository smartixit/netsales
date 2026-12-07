import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/membership/domain/entities/member_user_entity.dart';
import 'package:netsales/features/membership/domain/entities/membership_role_entity.dart';
import 'package:netsales/features/membership/domain/entities/workspace_member_entity.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_card.dart';

void main() {
  Widget harness(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, _) => MaterialApp(
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
  }

  testWidgets('shows member identity and each attribute once', (tester) async {
    const member = WorkspaceMemberEntity(
      id: 7,
      tenantId: 3,
      userId: 9,
      roleId: 2,
      statusRaw: 'ACTIVE',
      statusLabel: 'نشط',
      isOwner: true,
      createdAt: '2026-11-20T10:30:00Z',
      user: MemberUserEntity(
        userId: 9,
        userUuid: 'member-uuid',
        fullName: 'أحمد محمد',
        phoneNumber: '777123456',
      ),
      role: MembershipRoleEntity(
        roleId: 2,
        roleKey: 'NETWORK_ACCOUNTANT',
        roleName: 'محاسب الشبكة',
        scope: 'NETWORK',
      ),
    );

    var opened = false;
    await tester.pumpWidget(
      harness(
        MembershipCard(
          member: member,
          onTap: () => opened = true,
          actions: const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('أحمد محمد'), findsOneWidget);
    expect(find.text('محاسب الشبكة'), findsOneWidget);
    expect(find.text('777123456'), findsOneWidget);
    expect(find.text('نشط'), findsOneWidget);
    expect(find.text('مالك مساحة العمل'), findsOneWidget);
    expect(find.text(member.formattedJoinedDate), findsOneWidget);

    await tester.tap(find.text('أحمد محمد'));
    expect(opened, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not show owner badge for a regular member', (tester) async {
    const member = WorkspaceMemberEntity(
      id: 8,
      tenantId: 3,
      userId: 10,
      roleId: 3,
      statusRaw: 'SUSPENDED',
      statusLabel: 'موقوف',
      user: MemberUserEntity(
        userId: 10,
        userUuid: 'member-uuid-2',
        fullName: 'سالم علي',
        phoneNumber: '777654321',
      ),
      role: MembershipRoleEntity(
        roleId: 3,
        roleKey: 'NETWORK_USER',
        roleName: 'مشغل الشبكة',
        scope: 'NETWORK',
      ),
    );

    await tester.pumpWidget(
      harness(
        MembershipCard(
          member: member,
          onTap: () {},
          actions: const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('مالك مساحة العمل'), findsNothing);
    expect(find.text('مشغل الشبكة'), findsOneWidget);
    expect(find.text('777654321'), findsOneWidget);
    expect(find.text('موقوف'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
