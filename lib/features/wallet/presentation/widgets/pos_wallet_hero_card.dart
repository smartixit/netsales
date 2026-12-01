import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/features/wallet/domain/entities/pos_wallet_entity.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';

/// الملخص المالي الرئيسي لحساب نقطة البيع بأسلوب قيد التنفيذي الفاخر.
class PosWalletHeroCard extends StatelessWidget {
  const PosWalletHeroCard({super.key, required this.wallet, this.onRefresh});

  final PosWalletEntity wallet;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final accountingPresentation =
        EnumPresentationRegistry.resolveAccountingStatus(
          wallet.typedAccountingStatus,
          serverLabel: wallet.accountingStatusLabel,
        );
    final balanceFormatted = AmountFormatter.format(
      wallet.walletBalance.toStringAsFixed(2),
    );
    final openingBalanceFormatted = AmountFormatter.format(
      wallet.openingBalance.toStringAsFixed(2),
    );

    final balanceLabel = wallet.isDebit
        ? 'الرصيد المستحق (مدين)'
        : wallet.isCredit
        ? 'الرصيد المتاح (دائن)'
        : 'الرصيد الحالي';

    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? [
              colors.surfaceContainerHigh,
              colors.surfaceContainer,
              colors.surfaceContainerLow,
            ]
          : [
              colors.primary,
              colors.primary.withValues(alpha: 0.90),
              colors.secondary.withValues(alpha: 0.92),
            ],
    );

    final onHeader = isDark ? colors.onSurface : Colors.white;
    final onHeaderSub = isDark ? colors.onSurfaceVariant : Colors.white70;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: gradient,
        border: Border.all(
          color: isDark
              ? colors.outlineVariant.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: isDark ? 0.18 : 0.24),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Stack(
          children: [
            Positioned(
              left: -28,
              top: -28,
              child: IgnorePointer(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: onHeader.withValues(alpha: isDark ? 0.04 : 0.08),
                  ),
                ),
              ),
            ),
            Positioned(
              left: -12,
              bottom: -20,
              child: IgnorePointer(
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 112,
                  color: onHeader.withValues(alpha: isDark ? 0.04 : 0.07),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 46.r,
                        height: 46.r,
                        decoration: BoxDecoration(
                          color: isDark
                              ? colors.primary.withValues(alpha: 0.14)
                              : Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: isDark
                                ? colors.primary.withValues(alpha: 0.28)
                                : Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Icon(
                          Icons.account_balance_wallet_rounded,
                          color: isDark ? colors.primary : Colors.white,
                          size: 22.r,
                        ),
                      ),
                      AppSpacing.hSm,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              wallet.posName?.trim().isNotEmpty == true
                                  ? wallet.posName!
                                  : 'حساب نقطة البيع',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleMedium.copyWith(
                                color: onHeader,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            AppSpacing.vXxs,
                            Text(
                              wallet.networkName?.trim().isNotEmpty == true
                                  ? 'ضمن ${wallet.networkName}'
                                  : 'الحساب التشغيلي لنقطة البيع',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySmall.copyWith(
                                color: onHeaderSub,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (wallet.walletUuid.trim().isNotEmpty) ...[
                        AppSpacing.hXs,
                        InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          onTap: () {
                            HapticFeedback.lightImpact();
                            UrlLauncherService.copyToClipboard(
                              wallet.walletUuid,
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? colors.surfaceContainerHighest
                                  : Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.copy_rounded,
                                  size: 12.r,
                                  color: onHeaderSub,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '#${wallet.walletId}',
                                  style: AppTypography.labelSmall.copyWith(
                                    color: onHeader,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  AppSpacing.vLg,
                  Text(
                    balanceLabel,
                    style: AppTypography.labelMedium.copyWith(
                      color: onHeaderSub,
                    ),
                  ),
                  AppSpacing.vXxs,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            balanceFormatted,
                            maxLines: 1,
                            style: AppTypography.displaySmall.copyWith(
                              color: onHeader,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ),
                      ),
                      AppSpacing.hXs,
                      Text(
                        wallet.currencyCode,
                        style: AppTypography.titleSmall.copyWith(
                          color: onHeaderSub,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.vMd,
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      CustomStatusBadge(
                        label: wallet.status ? 'الحساب نشط' : 'الحساب موقوف',
                        tone: wallet.status
                            ? SemanticTone.success
                            : SemanticTone.danger,
                        isCompact: true,
                        showDot: true,
                      ),
                      CustomStatusBadge.fromPresentation(
                        accountingPresentation,
                        isCompact: true,
                      ),
                    ],
                  ),
                  AppSpacing.vMd,
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? colors.surfaceContainerHighest.withValues(
                              alpha: 0.6,
                            )
                          : Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.account_balance_outlined,
                          size: 16.r,
                          color: onHeaderSub,
                        ),
                        AppSpacing.hXs,
                        Expanded(
                          child: Text(
                            'الرصيد الافتتاحي',
                            style: AppTypography.bodySmall.copyWith(
                              color: onHeaderSub,
                            ),
                          ),
                        ),
                        Text(
                          '$openingBalanceFormatted ${wallet.currencyCode}',
                          style: AppTypography.titleSmall.copyWith(
                            color: onHeader,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
