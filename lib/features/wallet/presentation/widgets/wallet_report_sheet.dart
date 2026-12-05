import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';
import 'package:netsales/features/reports/presentation/screens/operational_reports_screen.dart';
import 'package:netsales/features/wallet/domain/entities/network_wallet_entity.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_entity.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

/// يفتح تقرير المحفظة داخل محرر التقارير التشغيلي الموحد.
class WalletReportSheet {
  WalletReportSheet._();

  static Future<void> showNetwork(
    BuildContext context,
    NetworkWalletEntity wallet,
  ) async {
    if (!PermissionService.to.can(AppPermissions.networkWalletsReport)) {
      return;
    }

    await CustomBottomSheet.show<void>(
      title: 'كشف حساب خزينة الشبكة',
      subtitle: wallet.networkName,
      leadingIcon: Icons.account_balance_rounded,
      maxHeightFactor: 0.96,
      scrollable: false,
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: OperationalReportsScreen(
          networkId: wallet.networkId,
          isNetworkWorkspace: true,
          organizationName: wallet.networkName,
          logoUrl: wallet.networkLogoUrl,
          embedded: true,
          showHeroCard: false,
          initialReportType: OperationalReportType.networkWallet,
        ),
      ),
    );
  }

  static Future<void> showPos(
    BuildContext context,
    PosWalletEntity wallet,
  ) async {
    if (!PermissionService.to.can(AppPermissions.posWalletsReport)) {
      return;
    }

    await CustomBottomSheet.show<void>(
      title: 'كشف حساب محفظة نقطة البيع',
      subtitle: wallet.posName,
      leadingIcon: Icons.point_of_sale_rounded,
      maxHeightFactor: 0.96,
      scrollable: false,
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: OperationalReportsScreen(
          networkId: wallet.networkId,
          posId: wallet.posId,
          isNetworkWorkspace: false,
          organizationName: wallet.posName,
          logoUrl: wallet.posLogoUrl,
          embedded: true,
          showHeroCard: false,
          initialReportType: OperationalReportType.posWallet,
        ),
      ),
    );
  }
}
