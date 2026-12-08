import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/features/wallet/domain/entities/wallet_log_entry.dart';
import 'package:netsales/features/wallet/presentation/utils/wallet_ledger_grouper.dart';
import 'package:netsales/widgets/tables/custom_ledger_table.dart';

/// محول بيانات دفتر المحفظة إلى جدول السجلات المشترك.
class WalletLedgerTable extends StatelessWidget {
  const WalletLedgerTable({
    super.key,
    required this.groups,
    this.onTapLog,
  });

  /// مجموعات الأيام الجاهزة من [WalletLedgerGrouper].
  final List<WalletLedgerDayGroup> groups;
  final void Function(WalletLogEntry log)? onTapLog;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return CustomLedgerTable(
      columns: [
        CustomLedgerColumn(
          label: 'البيان',
          width: 200 - AppSpacing.sm,
        ),
        CustomLedgerColumn(
          label: 'إيداع (+)',
          width: 96,
          alignment: TextAlign.end,
          labelColor: colors.success,
        ),
        CustomLedgerColumn(
          label: 'سحب (−)',
          width: 96,
          alignment: TextAlign.end,
          labelColor: colors.error,
        ),
        CustomLedgerColumn(
          label: 'الرصيد',
          width: 108 - AppSpacing.sm,
          alignment: TextAlign.end,
        ),
      ],
      groups: [
        for (final group in groups)
          CustomLedgerGroup(
            label: group.label,
            rows: group.entries.map((log) {
              final presentation =
                  EnumPresentationRegistry.resolveWalletOperationType(
                log.typedOperationType,
                serverLabel: log.operationTypeLabel,
              );
              final statement = log.statement.trim().isNotEmpty
                  ? log.statement.trim()
                  : presentation.label;
              final creator = log.createdByName?.trim();
              final entryDate = WalletLedgerGrouper.entryDate(log);
              final time =
                  entryDate == null ? '' : DateFormatter.time(entryDate);
              final meta = [
                if (time.isNotEmpty) time,
                if (creator?.isNotEmpty == true) creator!,
              ].join(' · ');
              final amount = AmountFormatter.formatValue(
                log.amount,
              );
              final balance = AmountFormatter.formatValue(
                log.balanceAfter,
              );

              return CustomLedgerRow(
                onTap: onTapLog == null ? null : () => onTapLog!(log),
                cells: [
                  CustomLedgerCell(
                    text: statement,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          statement,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmall.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (meta.isNotEmpty)
                          Text(
                            meta,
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
                  CustomLedgerCell(
                    text: log.isDeposit ? amount : '—',
                    color: log.isDeposit
                        ? colors.success
                        : colors.onSurfaceVariant.withValues(alpha: 0.45),
                    fontWeight:
                        log.isDeposit ? FontWeight.w700 : FontWeight.w400,
                  ),
                  CustomLedgerCell(
                    text: log.isWithdraw ? amount : '—',
                    color: log.isWithdraw
                        ? colors.error
                        : colors.onSurfaceVariant.withValues(alpha: 0.45),
                    fontWeight:
                        log.isWithdraw ? FontWeight.w700 : FontWeight.w400,
                  ),
                  CustomLedgerCell(
                    text: balance,
                    fontWeight: FontWeight.w700,
                  ),
                ],
              );
            }).toList(),
          ),
      ],
    );
  }
}
