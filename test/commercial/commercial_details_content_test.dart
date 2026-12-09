import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_themes.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_identity_header.dart';
import 'package:netsales/features/commercial/presentation/widgets/network_details_content.dart';
import 'package:netsales/features/commercial/presentation/widgets/pos_details_content.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/images/custom_avatar_badge.dart';

Widget buildTestable(Widget child, {ThemeMode themeMode = ThemeMode.light}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    builder: (context, _) => MaterialApp(
      theme: AppThemes.light,
      darkTheme: AppThemes.dark,
      themeMode: themeMode,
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
    'detail hero groups edit and delete actions responsively with theme colors',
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
        onDelete: noop,
      );

      for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
        for (final width in [
          320.0,
          360.0,
          375.0,
          599.0,
          600.0,
          768.0,
          1200.0,
        ]) {
          tester.view.physicalSize = Size(width, 812);
          await tester.pumpWidget(buildTestable(hero, themeMode: themeMode));
          await tester.pumpAndSettle();

          expect(find.byType(CustomAvatarBadge), findsOneWidget);

          expect(
            tester.takeException(),
            isNull,
            reason: 'The detail hero must not overflow at width $width.',
          );
          expect(find.byTooltip('تحديث البيانات'), findsOneWidget);
          expect(find.byTooltip('نقل إلى المحذوفات'), findsOneWidget);

          final buttons = tester
              .widgetList<CustomButton>(find.byType(CustomButton))
              .toList();
          final expectedColors = themeMode == ThemeMode.dark
              ? AppColors.darkColors
              : AppColors.lightColors;

          expect(buttons, hasLength(2));
          expect(buttons[0].backgroundColor, expectedColors.secondaryContainer);
          expect(
            buttons[0].foregroundColor,
            expectedColors.onSecondaryContainer,
          );
          expect(buttons[1].backgroundColor, expectedColors.errorContainer);
          expect(buttons[1].foregroundColor, expectedColors.onErrorContainer);
        }
      }
    },
  );

  testWidgets(
    'network detail actions appear only when their capabilities are granted',
    (tester) async {
      var editCount = 0;
      var deleteCount = 0;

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
      expect(find.byTooltip('نقل إلى المحذوفات'), findsNothing);

      await tester.pumpWidget(
        buildTestable(
          NetworkDetailsContent(
            network: network,
            errorMessage: null,
            canViewFinancials: false,
            canViewRelationships: false,
            canManageMembers: false,
            canEdit: true,
            canDelete: true,
            onRetry: noop,
            onCopyReference: noop,
            onCopyPhone: null,
            onCopyEmail: null,
            onOpenWallet: noop,
            onOpenRelationships: noop,
            onOpenMembers: noop,
            onEdit: () => editCount++,
            onDelete: () => deleteCount++,
          ),
        ),
      );

      expect(find.byTooltip('تحديث البيانات'), findsOneWidget);
      expect(find.byTooltip('نقل إلى المحذوفات'), findsOneWidget);
      await tester.tap(find.byTooltip('تحديث البيانات'));
      await tester.tap(find.byTooltip('نقل إلى المحذوفات'));
      expect(editCount, 1);
      expect(deleteCount, 1);
    },
  );

  testWidgets(
    'POS detail actions appear only when their capabilities are granted',
    (tester) async {
      var editCount = 0;
      var deleteCount = 0;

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
      expect(find.byTooltip('نقل إلى المحذوفات'), findsNothing);

      await tester.pumpWidget(
        buildTestable(
          PosDetailsContent(
            pos: pos,
            errorMessage: null,
            canOpenWalletStatement: false,
            canViewRelationships: false,
            canManageMembers: false,
            canEdit: true,
            canDelete: true,
            onRetry: noop,
            onCopyReference: noop,
            onCopyPhone: null,
            onCopyEmail: null,
            onOpenWallet: noop,
            onOpenRelationships: noop,
            onOpenMembers: noop,
            onEdit: () => editCount++,
            onDelete: () => deleteCount++,
          ),
        ),
      );

      expect(find.byTooltip('تحديث البيانات'), findsOneWidget);
      expect(find.byTooltip('نقل إلى المحذوفات'), findsOneWidget);
      await tester.tap(find.byTooltip('تحديث البيانات'));
      await tester.tap(find.byTooltip('نقل إلى المحذوفات'));
      expect(editCount, 1);
      expect(deleteCount, 1);
    },
  );
}
