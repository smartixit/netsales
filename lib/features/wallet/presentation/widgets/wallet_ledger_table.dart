import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/features/wallet/domain/entities/wallet_log_entry.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

/// جدول دفتر محاسبة احترافي بأسلوب `LedgerTable` في قيد.
///
/// يستقبل الحركات مجمعة بالتاريخ من المتحكم ويعرضها بأعمدة ثابتة
/// (البيان | إيداع | سحب | الرصيد) مع تمرير أفقي سلس دون أي دوال مساعدة خاصة.
class WalletLedgerTable extends StatelessWidget {
  const WalletLedgerTable({
    super.key,
    required this.groupedLogs,
    this.onTapLog,
  });

  final Map<String, List<WalletLogEntry>> groupedLogs;
  final void Function(WalletLogEntry log)? onTapLog;

  static const double _descWidth = 200;
  static const double _creditWidth = 96;
  static const double _debitWidth = 96;
  static const double _balanceWidth = 108;
  static const double _totalWidth =
      _descWidth + _creditWidth + _debitWidth + _balanceWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return CustomSurfaceCard(
      padding: EdgeInsets.zero,
      borderColor: colors.outlineVariant.withValues(alpha: 0.55),
      child: ClipRRect(
        borderRadius: AppRadius.lgRadius,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: _totalWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _LedgerHeaderRow(),
                for (final entry in groupedLogs.entries) ...[
                  _LedgerGroupBar(
                    label: entry.key,
                    count: entry.value.length,
                  ),
                  for (var i = 0; i < entry.value.length; i++)
                    _LedgerDataRow(
                      log: entry.value[i],
                      isEven: i.isOdd,
                      onTap: onTapLog == null
                          ? null
                          : () => onTapLog!(entry.value[i]),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LedgerHeaderRow extends StatelessWidget {
  const _LedgerHeaderRow();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: 38.h,
      color: colors.surfaceContainerHigh,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        children: [
          SizedBox(
            width: WalletLedgerTable._descWidth - AppSpacing.sm,
            child: Text(
              'البيان',
              style: AppTypography.labelMedium.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(
            width: WalletLedgerTable._creditWidth,
            child: Text(
              'إيداع (+)',
              textAlign: TextAlign.end,
              style: AppTypography.labelMedium.copyWith(
                color: colors.success,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(
            width: WalletLedgerTable._debitWidth,
            child: Text(
              'سحب (−)',
              textAlign: TextAlign.end,
              style: AppTypography.labelMedium.copyWith(
                color: colors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(
            width: WalletLedgerTable._balanceWidth - AppSpacing.sm,
            child: Text(
              'الرصيد',
              textAlign: TextAlign.end,
              style: AppTypography.labelMedium.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LedgerGroupBar extends StatelessWidget {
  const _LedgerGroupBar({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: 32.h,
      color: colors.surfaceContainerLow,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        children: [
          Icon(
            Icons.calendar_today_outlined,
            size: 13.r,
            color: colors.primary,
          ),
          AppSpacing.hXs,
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          AppSpacing.hXs,
          Text(
            '($count)',
            style: AppTypography.labelSmall.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LedgerDataRow extends StatelessWidget {
  const _LedgerDataRow({
    required this.log,
    required this.isEven,
    this.onTap,
  });

  final WalletLogEntry log;
  final bool isEven;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final presentation = EnumPresentationRegistry.resolveWalletOperationType(
      log.typedOperationType,
      serverLabel: log.operationTypeLabel,
    );
    final formattedAmount = AmountFormatter.format(
      log.amount.toStringAsFixed(2),
    );
    final formattedBalance = AmountFormatter.format(
      log.balanceAfter.toStringAsFixed(2),
    );

    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: 52.h),
        color: isEven ? colors.surfaceContainerLowest : colors.surface,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            SizedBox(
              width: WalletLedgerTable._descWidth - AppSpacing.sm,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    log.statement.trim().isNotEmpty
                        ? log.statement
                        : presentation.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (log.createdByName?.trim().isNotEmpty == true)
                    Text(
                      log.createdByName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSmall.copyWith(
                        color: colors.onSurfaceVariant,
                        fontSize: 10.sp,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              width: WalletLedgerTable._creditWidth,
              child: Text(
                log.isDeposit ? formattedAmount : '—',
                textAlign: TextAlign.end,
                style: AppTypography.bodySmall.copyWith(
                  color: log.isDeposit
                      ? colors.success
                      : colors.onSurfaceVariant.withValues(alpha: 0.45),
                  fontWeight: log.isDeposit ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
            SizedBox(
              width: WalletLedgerTable._debitWidth,
              child: Text(
                log.isWithdraw ? formattedAmount : '—',
                textAlign: TextAlign.end,
                style: AppTypography.bodySmall.copyWith(
                  color: log.isWithdraw
                      ? colors.error
                      : colors.onSurfaceVariant.withValues(alpha: 0.45),
                  fontWeight: log.isWithdraw ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
            SizedBox(
              width: WalletLedgerTable._balanceWidth - AppSpacing.sm,
              child: Text(
                formattedBalance,
                textAlign: TextAlign.end,
                style: AppTypography.bodySmall.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
