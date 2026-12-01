import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/features/wallet/domain/entities/wallet_log_entry.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

/// سطر دفتر حسابات أنيق لحركة محفظة واحدة بأسلوب قيد المصرفي.
class PosWalletLedgerTile extends StatelessWidget {
  const PosWalletLedgerTile({super.key, required this.log, this.onTap});

  final WalletLogEntry log;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final operation = log.typedOperationType;
    final presentation = EnumPresentationRegistry.resolveWalletOperationType(
      operation,
      serverLabel: log.operationTypeLabel,
    );
    final isDeposit = log.isDeposit;
    final isWithdraw = log.isWithdraw;
    final amountPrefix = log.amount == 0
        ? ''
        : isDeposit
        ? '+'
        : isWithdraw
        ? '−'
        : '';
    final amountColor = isDeposit
        ? colors.success
        : isWithdraw
        ? colors.error
        : colors.onSurface;
    final amountFormatted = AmountFormatter.format(
      log.amount.toStringAsFixed(2),
    );
    final afterFormatted = AmountFormatter.format(
      log.balanceAfter.toStringAsFixed(2),
    );

    var dateFormatted = log.logDate ?? log.createdAt ?? '';
    if (dateFormatted.isNotEmpty) {
      try {
        final parsed = DateTime.parse(dateFormatted);
        dateFormatted =
            '${DateFormatter.date(parsed)} • ${DateFormatter.time(parsed)}';
      } catch (_) {}
    }

    final toneColor = presentation.tone.resolveColor(colors);

    return CustomSurfaceCard(
      onTap: onTap,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      borderColor: colors.outlineVariant.withValues(alpha: 0.42),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              color: toneColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isDeposit
                  ? Icons.arrow_upward_rounded
                  : isWithdraw
                  ? Icons.arrow_downward_rounded
                  : (presentation.icon ?? Icons.swap_horiz_rounded),
              size: 18.r,
              color: toneColor,
            ),
          ),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.statement.trim().isNotEmpty
                      ? log.statement
                      : presentation.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                AppSpacing.vXxs,
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (dateFormatted.isNotEmpty)
                      Text(
                        dateFormatted,
                        style: AppTypography.labelSmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    if (log.createdByName?.trim().isNotEmpty == true)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 1.h,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          log.createdByName!,
                          style: AppTypography.labelSmall.copyWith(
                            color: colors.onSurfaceVariant,
                            fontSize: 10.sp,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          AppSpacing.hSm,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$amountPrefix$amountFormatted ${log.currencyCode}',
                maxLines: 1,
                style: AppTypography.bodyMedium.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
              AppSpacing.vXxs,
              Text(
                'الرصيد: $afterFormatted',
                maxLines: 1,
                style: AppTypography.labelSmall.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
