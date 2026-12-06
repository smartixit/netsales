import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:rolling_number/rolling_number.dart';

/// بطاقة حساب موحدة لمحفظة الشبكة ومحفظة نقطة البيع.
class CustomWalletBalanceCard extends StatelessWidget {
  const CustomWalletBalanceCard({
    required this.title,
    required this.subtitle,
    required this.logoUrl,
    required this.walletUuid,
    required this.balance,
    required this.currencyCode,
    required this.balanceLabel,
    required this.isBalanceHidden,
    required this.onToggleVisibility,
    this.secondaryLogoUrl,
    this.onRefresh,
    this.isRefreshing = false,
    this.onReport,
    this.onAddRecord,
    super.key,
  });

  final String title;
  final String subtitle;
  final String? logoUrl;
  final String walletUuid;
  final double balance;
  final String currencyCode;
  final String balanceLabel;
  final bool isBalanceHidden;
  final VoidCallback onToggleVisibility;
  final String? secondaryLogoUrl;
  final VoidCallback? onRefresh;
  final bool isRefreshing;
  final VoidCallback? onReport;
  final VoidCallback? onAddRecord;

  String get _presentedBalance {
    if (isBalanceHidden) return '••••••••';
    final sign = balance > 0
        ? '+'
        : balance < 0
        ? '−'
        : '';
    return sign + AmountFormatter.format(balance.abs().toStringAsFixed(2));
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/wallet_bg.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.08),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.16),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _WalletBrandAvatar(url: logoUrl, size: 40.r),
                    if (secondaryLogoUrl?.trim().isNotEmpty == true)
                      Transform.translate(
                        offset: Offset(-8.r, 0),
                        child: _WalletBrandAvatar(
                          url: secondaryLogoUrl,
                          size: 32.r,
                        ),
                      ),
                    SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleSmall.copyWith(
                              color: Colors.white,
                              fontWeight: AppTypography.bold,
                              shadows: const [
                                Shadow(color: Colors.black38, blurRadius: 8),
                              ],
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.86),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.md),
                Text(
                  balanceLabel,
                  textAlign: TextAlign.center,
                  style: AppTypography.labelSmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                    shadows: const [
                      Shadow(color: Colors.black45, blurRadius: 6),
                    ],
                  ),
                ),
                SizedBox(height: 3.h),
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: isBalanceHidden
                                ? Text(
                                    _presentedBalance,
                                    maxLines: 1,
                                    style: AppTypography.currencyDisplay.copyWith(
                                      color: Colors.white,
                                      fontWeight: AppTypography.bold,
                                      letterSpacing: 0.2,
                                      shadows: const [
                                        Shadow(
                                          color: Colors.black45,
                                          blurRadius: 7,
                                        ),
                                      ],
                                    ),
                                  )
                                : RollingNumber(
                                    value: _presentedBalance,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.visible,
                                    style: AppTypography.currencyDisplay.copyWith(
                                      color: Colors.white,
                                      fontWeight: AppTypography.bold,
                                      letterSpacing: -0.5,
                                      shadows: const [
                                        Shadow(
                                          color: Colors.black45,
                                          blurRadius: 7,
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      SizedBox(width: AppSpacing.xs),
                      Text(
                        currencyCode,
                        style: AppTypography.currencySymbol.copyWith(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontWeight: AppTypography.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.fingerprint_rounded,
                      size: 13.r,
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                    SizedBox(width: 4.w),
                    Flexible(
                      child: Text(
                        walletUuid.isEmpty ? 'معرف المحفظة غير متاح' : walletUuid,
                        maxLines: 1,
                        textDirection: TextDirection.ltr,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: Colors.white.withValues(alpha: 0.86),
                          letterSpacing: 0.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (walletUuid.isNotEmpty) ...[
                      SizedBox(width: AppSpacing.xs),
                      CustomButton.glass(
                        icon: Icons.copy_rounded,
                        iconSize: 13.r,
                        width: 26.r,
                        height: 26.r,
                        tooltip: 'نسخ رقم المحفظة',
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          UrlLauncherService.copyToClipboard(walletUuid);
                        },
                      ),
                    ],
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    if (onReport != null) ...[
                      CustomButton.glass(
                        icon: Icons.receipt_long_rounded,
                        tooltip: 'كشف حساب المحفظة',
                        onPressed: onReport,
                      ),
                      SizedBox(width: AppSpacing.xs),
                    ],
                    if (onRefresh != null) ...[
                      CustomButton.glass(
                        icon: Icons.sync_rounded,
                        tooltip: 'تحديث المحفظة',
                        onPressed: isRefreshing ? null : onRefresh,
                        loading: isRefreshing,
                      ),
                      SizedBox(width: AppSpacing.xs),
                    ],
                    CustomButton.glass(
                      icon: isBalanceHidden
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                      tooltip: isBalanceHidden ? 'إظهار الرصيد' : 'إخفاء الرصيد',
                      onPressed: onToggleVisibility,
                    ),
                    if (onAddRecord != null) ...[
                      SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: CustomButton.glass(
                          text: 'إضافة سجل',
                          prefix: Icons.add_rounded,
                          onPressed: onAddRecord,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletBrandAvatar extends StatelessWidget {
  const _WalletBrandAvatar({required this.url, required this.size});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url?.trim() ?? '';
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(2.r),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.2),
        border: Border.all(color: Colors.white.withValues(alpha: 0.72)),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: ClipOval(
        child: imageUrl.isEmpty
            ? ColoredBox(
                color: Colors.white.withValues(alpha: 0.18),
                child: Icon(
                  Icons.account_balance_rounded,
                  color: Colors.white,
                  size: size * 0.56,
                ),
              )
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(
                  color: Colors.white.withValues(alpha: 0.18),
                  child: Icon(
                    Icons.business_rounded,
                    color: Colors.white,
                    size: size * 0.56,
                  ),
                ),
              ),
      ),
    );
  }
}
