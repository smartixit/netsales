import 'package:flutter/material.dart';
import 'package:netsales/features/wallet/domain/entities/network_wallet_entity.dart';
import 'package:netsales/features/wallet/presentation/widgets/wallet_balance_card.dart';

/// بطاقة الرصيد الرئيسية لخزينة الشبكة.
class NetworkWalletHeroCard extends StatelessWidget {
  const NetworkWalletHeroCard({
    super.key,
    required this.wallet,
    required this.isBalanceHidden,
    required this.onToggleVisibility,
    this.onRefresh,
    this.isRefreshing = false,
    this.onExportStatement,
  });

  final NetworkWalletEntity wallet;
  final bool isBalanceHidden;
  final VoidCallback onToggleVisibility;
  final VoidCallback? onRefresh;
  final bool isRefreshing;
  final VoidCallback? onExportStatement;

  @override
  Widget build(BuildContext context) {
    return WalletBalanceCard(
      title: wallet.networkName?.trim().isNotEmpty == true
          ? wallet.networkName!
          : 'محفظة خزينة الشبكة',
      subtitle: 'الخزينة التشغيلية للشبكة',
      logoUrl: wallet.networkLogoUrl,
      walletUuid: wallet.walletUuid,
      balance: wallet.walletBalance,
      currencyCode: wallet.currencyCode,
      balanceLabel: 'الرصيد التشغيلي',
      isBalanceHidden: isBalanceHidden,
      onToggleVisibility: onToggleVisibility,
      onRefresh: onRefresh,
      isRefreshing: isRefreshing,
      onReport: onExportStatement,
    );
  }
}
