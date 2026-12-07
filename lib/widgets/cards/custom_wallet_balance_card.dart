import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/images/custom_cached_image.dart';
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
    return SizedBox(
      height: 250.h,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 360;

          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/wallet_bg.png',
                fit: BoxFit.fill,
                alignment: Alignment.center,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  20.w,
                  18.h,
                  20.w,
                  12.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                        AppSpacing.hXs,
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
                                    Shadow(
                                      color: Colors.black38,
                                      blurRadius: 8,
                                    ),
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
                    Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Directionality(
                              textDirection: TextDirection.rtl,
                              child: isBalanceHidden
                                  ? Text(
                                      _presentedBalance,
                                      maxLines: 1,
                                      style: AppTypography.currencyDisplay
                                          .copyWith(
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
                                      style: AppTypography.currencyDisplay
                                          .copyWith(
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
                            AppSpacing.hXs,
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
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.start,
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            if (onReport != null)
                              CustomButton.glass(
                                icon: Icons.receipt_long_rounded,
                                tooltip: 'كشف حساب المحفظة',
                                onPressed: onReport,
                              ),
                            if (onRefresh != null)
                              CustomButton.glass(
                                icon: Icons.sync_rounded,
                                tooltip: 'تحديث المحفظة',
                                onPressed: isRefreshing ? null : onRefresh,
                                loading: isRefreshing,
                              ),
                            CustomButton.glass(
                              icon: isBalanceHidden
                                  ? Icons.visibility_rounded
                                  : Icons.visibility_off_rounded,
                              tooltip: isBalanceHidden
                                  ? 'إظهار الرصيد'
                                  : 'إخفاء الرصيد',
                              onPressed: onToggleVisibility,
                            ),
                            if (onAddRecord != null)
                              isCompact
                                  ? CustomButton.glass(
                                      icon: Icons.add_rounded,
                                      tooltip: 'إضافة سجل',
                                      onPressed: onAddRecord,
                                    )
                                  : CustomButton.glass(
                                      text: 'إضافة سجل',
                                      prefix: Icons.add_rounded,
                                      width: 116.w,
                                      tooltip: 'إضافة سجل',
                                      onPressed: onAddRecord,
                                    ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                walletUuid.isEmpty ? 'XXXXXXXXXX' : walletUuid,
                                maxLines: 1,
                                textDirection: TextDirection.ltr,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.labelMedium.copyWith(
                                  color: Colors.white.withValues(alpha: 0.86),
                                  letterSpacing: 0.2,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (walletUuid.isNotEmpty) ...[
                              AppSpacing.hXs,
                              CustomButton.glass(
                                icon: Icons.copy_rounded,
                                iconSize: 13.r,
                                width: 26.r,
                                height: 26.r,
                                tooltip: 'نسخ رقم المحفظة',
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  UrlLauncherService.copyToClipboard(
                                    walletUuid,
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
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
    final fallbackIcon = imageUrl.isEmpty
        ? Icons.account_balance_rounded
        : Icons.business_rounded;
    final fallback = ColoredBox(
      color: Colors.white.withValues(alpha: 0.18),
      child: Icon(fallbackIcon, color: Colors.white, size: size * 0.56),
    );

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
        child: CustomCachedImage(
          url: imageUrl.isEmpty ? null : imageUrl,
          width: size - 4.r,
          height: size - 4.r,
          fit: BoxFit.cover,
          placeholder: fallback,
          fallback: fallback,
        ),
      ),
    );
  }
}
