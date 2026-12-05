import 'package:flutter/material.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_entity.dart';
import 'package:netsales/features/wallet/presentation/widgets/wallet_balance_card.dart';

/// بطاقة الرصيد الرئيسية لمحفظة نقطة البيع.
class PosWalletHeroCard extends StatelessWidget {
  const PosWalletHeroCard({
    super.key,
    required this.wallet,
    required this.isBalanceHidden,
    required this.onToggleVisibility,
    this.onRefresh,
    this.isRefreshing = false,
    this.onReport,
    this.onAddRecord,
  });

  final PosWalletEntity wallet;
  final bool isBalanceHidden;
  final VoidCallback onToggleVisibility;
  final VoidCallback? onRefresh;
  final bool isRefreshing;
  final VoidCallback? onReport;
  final VoidCallback? onAddRecord;

  @override
  Widget build(BuildContext context) {
    final balanceLabel = wallet.isDebit
        ? 'الرصيد المستحق (مدين)'
        : wallet.isCredit
        ? 'الرصيد المتاح (دائن)'
        : 'الرصيد الحالي';

    return WalletBalanceCard(
      title: wallet.posName?.trim().isNotEmpty == true
          ? wallet.posName!
          : 'محفظة نقطة البيع',
      subtitle: wallet.networkName?.trim().isNotEmpty == true
          ? 'ضمن ' + wallet.networkName!
          : 'حساب نقطة البيع',
      logoUrl: wallet.posLogoUrl,
      secondaryLogoUrl: wallet.networkLogoUrl,
      walletUuid: wallet.walletUuid,
      balance: wallet.walletBalance,
      currencyCode: wallet.currencyCode,
      balanceLabel: balanceLabel,
      isBalanceHidden: isBalanceHidden,
      onToggleVisibility: onToggleVisibility,
      onRefresh: onRefresh,
      isRefreshing: isRefreshing,
      onReport: onReport,
      onAddRecord: onAddRecord,
    );
  }
}
