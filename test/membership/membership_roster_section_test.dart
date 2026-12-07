import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/membership/domain/entities/member_user_entity.dart';
import 'package:netsales/features/membership/domain/entities/membership_role_entity.dart';
import 'package:netsales/features/membership/domain/entities/workspace_member_entity.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_card.dart';
import 'package:netsales/features/membership/presentation/widgets/membership_roster_section.dart';

void main() {
  Widget harness(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      builder: (context, _) => MaterialApp(
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: CustomScrollView(slivers: [child]),
          ),
        ),
      ),
    );
  }

  WorkspaceMemberEntity member({
    required int id,
    required String name,
    required String phone,
    required String roleKey,
    required String roleName,
    required String status,
  }) {
    return WorkspaceMemberEntity(
      id: id,
      tenantId: 3,
      userId: id + 10,
      roleId: id + 20,
      statusRaw: status,
      createdAt: '2026-11-20T10:30:00Z',
      user: MemberUserEntity(
        userId: id + 10,
        userUuid: 'member-$id',
        fullName: name,
        phoneNumber: phone,
      ),
      role: MembershipRoleEntity(
        roleId: id + 20,
        roleKey: roleKey,
        roleName: roleName,
        scope: 'NETWORK',
      ),
    );
  }

  testWidgets(
    'presents members in one lazy roster and opens the selected row',
    (tester) async {
      var openedMemberId = 0;
      final members = [
        member(
          id: 1,
          name: 'أحمد محمد',
          phone: '777123456',
          roleKey: 'NETWORK_ACCOUNTANT',
          roleName: 'محاسب الشبكة',
          status: 'ACTIVE',
        ),
        member(
          id: 2,
          name: 'سالم علي',
          phone: '777654321',
          roleKey: 'NETWORK_USER',
          roleName: 'مشغل الشبكة',
          status: 'SUSPENDED',
        ),
      ];

      await tester.pumpWidget(
        harness(
          MembershipRosterSection(
            members: members,
            totalCount: 14,
            hasServerSummary: true,
            onMemberTap: (selected) => openedMemberId = selected.id,
            actionsBuilder: (_) => const SizedBox.shrink(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('الأعضاء'), findsOneWidget);
      expect(find.text('14 عضو'), findsOneWidget);
      expect(find.text('أحمد محمد'), findsOneWidget);
      expect(find.text('سالم علي'), findsOneWidget);
      expect(find.byType(MembershipCard), findsNWidgets(2));

      await tester.tap(find.text('سالم علي'));
      expect(openedMemberId, 2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('keeps the roster row within a narrow phone viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      harness(
        MembershipRosterSection(
          members: [
            member(
              id: 3,
              name: 'عبدالرحمن محمد عبدالله',
              phone: '777123456789',
              roleKey: 'NETWORK_ACCOUNTANT',
              roleName: 'محاسب الشبكة',
              status: 'ACTIVE',
            ),
          ],
          totalCount: 1,
          hasServerSummary: false,
          onMemberTap: (_) {},
          actionsBuilder: (_) => const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 عضو محمّل'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
