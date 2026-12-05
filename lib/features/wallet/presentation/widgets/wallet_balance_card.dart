import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:rolling_number/rolling_number.dart';

/// بطاقة حساب موحدة لمحفظة الشبكة ومحفظة نقطة البيع.
class WalletBalanceCard extends StatelessWidget {
  const WalletBalanceCard({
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
    final colors = context.colors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: AspectRatio(
        aspectRatio: 1.56,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/wallet_bg.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (_, _, _) => DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colors.primary, colors.secondary],
                  ),
                ),
              ),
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
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _WalletBrandAvatar(url: logoUrl, size: 42.r),
                      if (secondaryLogoUrl?.trim().isNotEmpty == true)
                        Transform.translate(
                          offset: Offset(-8.r, 0),
                          child: _WalletBrandAvatar(
                            url: secondaryLogoUrl,
                            size: 34.r,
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
                                fontWeight: FontWeight.w800,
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
                  SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.fingerprint_rounded,
                        size: 13.r,
                        color: Colors.white.withValues(alpha: 0.82),
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          walletUuid.isEmpty ? 'معرف المحفظة غير متاح' : walletUuid,
                          maxLines: 1,
                          textDirection: TextDirection.ltr,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSmall.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            letterSpacing: 0.25,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (walletUuid.isNotEmpty)
                        _WalletGlassIconButton(
                          icon: Icons.copy_rounded,
                          tooltip: 'نسخ رقم المحفظة',
                          compact: true,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            UrlLauncherService.copyToClipboard(walletUuid);
                          },
                        ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    balanceLabel,
                    style: AppTypography.labelMedium.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w600,
                      shadows: const [
                        Shadow(color: Colors.black45, blurRadius: 6),
                      ],
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: isBalanceHidden
                                ? Text(
                                    _presentedBalance,
                                    maxLines: 1,
                                    style: AppTypography.displaySmall.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.5,
                                    ),
                                  )
                                : RollingNumber(
                                    value: _presentedBalance,
                                    textAlign: TextAlign.start,
                                    overflow: TextOverflow.visible,
                                    style: AppTypography.displaySmall.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.5,
                                      shadows: const [
                                        Shadow(color: Colors.black45, blurRadius: 7),
                                      ],
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      SizedBox(width: AppSpacing.xs),
                      Text(
                        currencyCode,
                        style: AppTypography.titleSmall.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      if (onReport != null) ...[
                        _WalletGlassIconButton(
                          icon: Icons.receipt_long_rounded,
                          tooltip: 'كشف حساب المحفظة',
                          onTap: onReport,
                        ),
                        SizedBox(width: AppSpacing.xs),
                      ],
                      if (onRefresh != null) ...[
                        _WalletGlassIconButton(
                          icon: Icons.sync_rounded,
                          tooltip: 'تحديث المحفظة',
                          onTap: isRefreshing ? null : onRefresh,
                          spinning: isRefreshing,
                        ),
                        SizedBox(width: AppSpacing.xs),
                      ],
                      _WalletGlassIconButton(
                        icon: isBalanceHidden
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                        tooltip: isBalanceHidden ? 'إظهار الرصيد' : 'إخفاء الرصيد',
                        onTap: onToggleVisibility,
                      ),
                      if (onAddRecord != null) ...[
                        SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _WalletGlassActionButton(
                            label: 'إضافة سجل',
                            icon: Icons.add_rounded,
                            onTap: onAddRecord!,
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

class _WalletGlassIconButton extends StatefulWidget {
  const _WalletGlassIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.spinning = false,
    this.compact = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool spinning;
  final bool compact;

  @override
  State<_WalletGlassIconButton> createState() => _WalletGlassIconButtonState();
}

class _WalletGlassIconButtonState extends State<_WalletGlassIconButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    _syncRotation();
  }

  @override
  void didUpdateWidget(covariant _WalletGlassIconButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spinning != widget.spinning) _syncRotation();
  }

  void _syncRotation() {
    if (widget.spinning) {
      _rotationController.repeat();
    } else {
      _rotationController
        ..stop()
        ..reset();
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dimension = widget.compact ? 28.r : 38.r;
    return Tooltip(
      message: widget.tooltip,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.compact ? 10.r : 14.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Material(
            color: Colors.white.withValues(alpha: 0.17),
            child: InkWell(
              onTap: widget.onTap,
              child: Container(
                width: dimension,
                height: dimension,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                  borderRadius: BorderRadius.circular(
                    widget.compact ? 10.r : 14.r,
                  ),
                ),
                child: Center(
                  child: RotationTransition(
                    turns: _rotationController,
                    child: Icon(
                      widget.icon,
                      size: widget.compact ? 14.r : 19.r,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WalletGlassActionButton extends StatelessWidget {
  const _WalletGlassActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Colors.white.withValues(alpha: 0.19),
          child: InkWell(
            onTap: onTap,
            child: Container(
              height: 38.r,
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.38),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 19.r, color: Colors.white),
                  SizedBox(width: 5.w),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
