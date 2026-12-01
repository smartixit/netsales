import 'package:flutter/material.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/features/wallet/domain/entities/network_wallet_entity.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_entity.dart';
import 'package:netsales/widgets/cards/custom_detail_info_section.dart';

/// قسم البيانات المؤسسية والحوكمة لمحفظة الشبكة بأسلوب قيد.
class NetworkWalletInfoSection extends StatelessWidget {
  const NetworkWalletInfoSection({super.key, required this.wallet});

  final NetworkWalletEntity wallet;

  @override
  Widget build(BuildContext context) {
    final openingFormatted = AmountFormatter.format(
      wallet.openingBalance.toStringAsFixed(2),
    );

    return CustomDetailInfoSection(
      title: 'بيانات الخزينة والحوكمة',
      icon: Icons.verified_user_outlined,
      children: [
        CustomDetailInfoTile(
          icon: Icons.tag_rounded,
          label: 'المعرف المرجعي',
          value: wallet.walletUuid,
          onCopy: wallet.walletUuid.trim().isEmpty
              ? null
              : () => UrlLauncherService.copyToClipboard(wallet.walletUuid),
        ),
        const CustomDetailInfoDivider(),
        CustomDetailInfoTile(
          icon: Icons.account_balance_outlined,
          label: 'الرصيد الافتتاحي',
          value: '$openingFormatted ${wallet.currencyCode}',
        ),
        const CustomDetailInfoDivider(),
        CustomDetailInfoTile(
          icon: Icons.monetization_on_outlined,
          label: 'العملة المعتمدة',
          value: wallet.currencyCode,
        ),
        const CustomDetailInfoDivider(),
        const CustomDetailInfoTile(
          icon: Icons.lock_outline_rounded,
          label: 'ضبط الحوكمة',
          value: 'دفتر أستاذ آلي — غير قابل للتعديل اليدوي',
        ),
      ],
    );
  }
}

/// قسم البيانات المؤسسية والحوكمة لمحفظة نقطة البيع بأسلوب قيد.
class PosWalletInfoSection extends StatelessWidget {
  const PosWalletInfoSection({super.key, required this.wallet});

  final PosWalletEntity wallet;

  @override
  Widget build(BuildContext context) {
    final openingFormatted = AmountFormatter.format(
      wallet.openingBalance.toStringAsFixed(2),
    );

    return CustomDetailInfoSection(
      title: 'بيانات الحساب والمركز المالي',
      icon: Icons.info_outline_rounded,
      children: [
        CustomDetailInfoTile(
          icon: Icons.tag_rounded,
          label: 'المعرف المرجعي',
          value: wallet.walletUuid,
          onCopy: wallet.walletUuid.trim().isEmpty
              ? null
              : () => UrlLauncherService.copyToClipboard(wallet.walletUuid),
        ),
        const CustomDetailInfoDivider(),
        CustomDetailInfoTile(
          icon: Icons.account_balance_outlined,
          label: 'الرصيد الافتتاحي',
          value: '$openingFormatted ${wallet.currencyCode}',
        ),
        const CustomDetailInfoDivider(),
        CustomDetailInfoTile(
          icon: Icons.monetization_on_outlined,
          label: 'العملة المعتمدة',
          value: wallet.currencyCode,
        ),
        if (wallet.networkName?.trim().isNotEmpty == true) ...[
          const CustomDetailInfoDivider(),
          CustomDetailInfoTile(
            icon: Icons.hub_outlined,
            label: 'الشبكة المزودة',
            value: wallet.networkName!,
          ),
        ],
      ],
    );
  }
}
