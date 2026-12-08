import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_permissions.dart';
import 'package:netsales/core/services/permission_service.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';
import 'package:netsales/features/reports/presentation/bindings/operational_reports_binding.dart';
import 'package:netsales/features/reports/presentation/controllers/operational_reports_controller.dart';
import 'package:netsales/features/reports/presentation/screens/operational_reports_screen.dart';
import 'package:netsales/features/wallet/domain/entities/network_wallet_entity.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_entity.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

/// ينسق فتح محرر التقارير داخل نافذة المحفظة مع دورة حياة مستقلة لكل جلسة.
class WalletReportSheet {
  WalletReportSheet._();

  static int _sessionSequence = 0;

  static Future<void> showNetwork(
    BuildContext context,
    NetworkWalletEntity wallet,
  ) async {
    if (!PermissionService.to.can(AppPermissions.networkWalletsReport)) {
      return;
    }

    await _showIsolatedReport(
      context: context,
      title: 'كشف حساب خزينة الشبكة',
      subtitle: wallet.networkName,
      leadingIcon: Icons.account_balance_rounded,
      networkId: wallet.networkId,
      organizationName: wallet.networkName,
      logoUrl: wallet.networkLogoUrl,
      isNetworkWorkspace: true,
      reportType: OperationalReportType.networkWallet,
    );
  }

  static Future<void> showPos(
    BuildContext context,
    PosWalletEntity wallet,
  ) async {
    if (!PermissionService.to.can(AppPermissions.posWalletsReport)) {
      return;
    }

    await _showIsolatedReport(
      context: context,
      title: 'كشف حساب محفظة نقطة البيع',
      subtitle: wallet.posName,
      leadingIcon: Icons.point_of_sale_rounded,
      networkId: wallet.networkId,
      posId: wallet.posId,
      organizationName: wallet.posName,
      logoUrl: wallet.posLogoUrl,
      isNetworkWorkspace: false,
      reportType: OperationalReportType.posWallet,
    );
  }

  static Future<void> _showIsolatedReport({
    required BuildContext context,
    required String title,
    required String? subtitle,
    required IconData leadingIcon,
    required int networkId,
    int? posId,
    required String? organizationName,
    required String? logoUrl,
    required bool isNetworkWorkspace,
    required OperationalReportType reportType,
  }) async {
    final controllerTag = 'wallet-report-session-${++_sessionSequence}';
    final controller = Get.put<OperationalReportsController>(
      OperationalReportsBinding.createController(lockedReportType: reportType),
      tag: controllerTag,
    );

    // Configure the immutable wallet scope before the sheet's first frame.
    // configureScope publishes scopeNetworkId and catalog loading synchronously
    // before its first await, preventing a false "select workspace" empty state.
    unawaited(
      controller.configureScope(
        networkId: networkId,
        posId: posId,
        isNetworkWorkspace: isNetworkWorkspace,
        organizationName: organizationName,
        logoUrl: logoUrl,
        preferredType: reportType,
      ),
    );

    try {
      await CustomBottomSheet.show<void>(
        title: title,
        subtitle: subtitle,
        leadingIcon: leadingIcon,
        maxHeightFactor: 0.96,
        scrollable: false,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.78,
          child: OperationalReportsScreen(
            controllerTag: controllerTag,
            networkId: networkId,
            posId: posId,
            isNetworkWorkspace: isNetworkWorkspace,
            organizationName: organizationName,
            logoUrl: logoUrl,
            embedded: true,
            showHeroCard: false,
            reportSheetMode: true,
            initialReportType: reportType,
          ),
        ),
      );
    } finally {
      // Dispose only this sheet's controller. The workspace report controller
      // and the shared report use cases remain registered and unaffected.
      if (Get.isRegistered<OperationalReportsController>(tag: controllerTag)) {
        await Get.delete<OperationalReportsController>(
          tag: controllerTag,
          force: true,
        );
      }
    }
  }
}
