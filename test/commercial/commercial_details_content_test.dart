import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_identity_header.dart';
import 'package:netsales/features/commercial/presentation/widgets/network_details_content.dart';
import 'package:netsales/features/commercial/presentation/widgets/pos_details_content.dart';

Widget buildTestable(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    builder: (context, _) => MaterialApp(
      theme: AppThemes.light,
      darkTheme: AppThemes.dark,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  const network = NetworkEntity(
    networkId: 12,
    ownerId: 4,
    networkName: 'الشبكة الاختبارية',
    networkPhoneNumber: '771234567',
    status: 'ACTIVE',
  );

  const pos = PosEntity(
    posId: 8,
    ownerId: 2,
    posUuid: 'POS-0008',
    posName: 'نقطة البيع الاختبارية',
    posPhoneNumber: '772345678',
    status: 'ACTIVE',
  );

  void noop() {}


  testWidgets(
    'detail hero adapts its edit action across phone, tablet and desktop widths',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final hero = CommercialEntityIdentityHeader(
        name: 'شبكة الاتصالات التجارية ذات الاسم الطويل للاختبار',
        reference: 'NET-2026-000012345',
        logoUrl: null,
        statusBadge: const Chip(label: Text('قيد المراجعة')),
        fallbackIcon: Icons.hub_rounded,
        onCopyReference: noop,
        onEdit: noop,
      );

      for (final width in [320.0, 360.0, 375.0, 599.0, 600.0, 768.0]) {
        tester.view.physicalSize = Size(width, 812);
        await tester.pumpWidget(buildTestable(hero));
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: 'The detail hero must not overflow at width $width.',
        );
        expect(find.byTooltip('تحديث البيانات'), findsOneWidget);

        final editButton = tester.widget<CustomButton>(
          find.byType(CustomButton),
        );
        expect(
          editButton.backgroundColor,
          AppColors.lightColors.secondaryContainer,
          reason: 'The Hero icon must use the secondary action palette.',
        );
        expect(
          editButton.foregroundColor,
          AppColors.lightColors.onSecondaryContainer,
        );
      }
    },
  );

  testWidgets(
    'network edit icon is shown in the identity hero only when canEdit is true',
    (tester) async {
      var editCount = 0;
      await tester.pumpWidget(
        buildTestable(
          NetworkDetailsContent(
            network: network,
            errorMessage: null,
            canViewFinancials: false,
            canViewRelationships: false,
            canManageMembers: false,
            canEdit: false,
            canDelete: false,
            onRetry: noop,
            onCopyReference: noop,
            onCopyPhone: null,
            onCopyEmail: null,
            onOpenWallet: noop,
            onOpenRelationships: noop,
            onOpenMembers: noop,
            onEdit: noop,
            onDelete: noop,
          ),
        ),
      );

      expect(find.byTooltip('تحديث البيانات'), findsNothing);

      await tester.pumpWidget(
        buildTestable(
          NetworkDetailsContent(
            network: network,
            errorMessage: null,
            canViewFinancials: false,
            canViewRelationships: false,
            canManageMembers: false,
            canEdit: true,
            canDelete: false,
            onRetry: noop,
            onCopyReference: noop,
            onCopyPhone: null,
            onCopyEmail: null,
            onOpenWallet: noop,
            onOpenRelationships: noop,
            onOpenMembers: noop,
            onEdit: () => editCount++,
            onDelete: noop,
          ),
        ),
      );

      expect(find.byTooltip('تحديث البيانات'), findsOneWidget);
      await tester.tap(find.byTooltip('تحديث البيانات'));
      expect(editCount, 1);
    },
  );

  testWidgets(
    'POS edit icon is shown in the identity hero only when canEdit is true',
    (tester) async {
      var editCount = 0;
      await tester.pumpWidget(
        buildTestable(
          PosDetailsContent(
            pos: pos,
            errorMessage: null,
            canOpenWalletStatement: false,
            canViewRelationships: false,
            canManageMembers: false,
            canEdit: false,
            canDelete: false,
            onRetry: noop,
            onCopyReference: noop,
            onCopyPhone: null,
            onCopyEmail: null,
            onOpenWallet: noop,
            onOpenRelationships: noop,
            onOpenMembers: noop,
            onEdit: noop,
            onDelete: noop,
          ),
        ),
      );

      expect(find.byTooltip('تحديث البيانات'), findsNothing);

      await tester.pumpWidget(
        buildTestable(
          PosDetailsContent(
            pos: pos,
            errorMessage: null,
            canOpenWalletStatement: false,
            canViewRelationships: false,
            canManageMembers: false,
            canEdit: true,
            canDelete: false,
            onRetry: noop,
            onCopyReference: noop,
            onCopyPhone: null,
            onCopyEmail: null,
            onOpenWallet: noop,
            onOpenRelationships: noop,
            onOpenMembers: noop,
            onEdit: () => editCount++,
            onDelete: noop,
          ),
        ),
      );

      expect(find.byTooltip('تحديث البيانات'), findsOneWidget);
      await tester.tap(find.byTooltip('تحديث البيانات'));
      expect(editCount, 1);
    },
  );
}
