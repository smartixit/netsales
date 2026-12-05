import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/features/wallet/domain/entities/wallet_log_entry.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/cards/custom_detail_info_section.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

/// تفاصيل قيد مالي داخل النافذة السفلية الموحدة.
class WalletLedgerDetailSheet extends StatelessWidget {
  const WalletLedgerDetailSheet({super.key, required this.log});

  final WalletLogEntry log;

  static Future<void> show(BuildContext context, WalletLogEntry log) =>
      CustomBottomSheet.show<void>(
        title: 'تفاصيل الحركة المالية',
        subtitle: 'رقم القيد #' + log.logId.toString(),
        leadingIcon: Icons.receipt_long_rounded,
        scrollable: true,
        padding: EdgeInsets.zero,
        maxHeightFactor: 0.86,
        child: WalletLedgerDetailSheet(log: log),
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final presentation = EnumPresentationRegistry.resolveWalletOperationType(
      log.typedOperationType,
      serverLabel: log.operationTypeLabel,
    );
    final isDeposit = log.isDeposit;
    final isWithdraw = log.isWithdraw;
    final amountColor = isDeposit
        ? colors.success
        : isWithdraw
        ? colors.error
        : colors.onSurface;
    final prefix = log.amount == 0
        ? ''
        : isDeposit
        ? '+'
        : isWithdraw
        ? '−'
        : '';

    final amountFormatted = AmountFormatter.format(
      log.amount.toStringAsFixed(2),
    );
    final beforeFormatted = AmountFormatter.format(
      log.balanceBefore.toStringAsFixed(2),
    );
    final afterFormatted = AmountFormatter.format(
      log.balanceAfter.toStringAsFixed(2),
    );

    var dateFormatted = log.logDate ?? log.createdAt ?? 'غير محدد';
    final parsed = DateTime.tryParse(dateFormatted);
    if (parsed != null) {
      dateFormatted =
          DateFormatter.date(parsed) + ' • ' + DateFormatter.time(parsed);
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.cardPadding,
        AppSpacing.md,
        AppSpacing.cardPadding,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              CustomStatusBadge.fromPresentation(
                presentation,
                isCompact: true,
              ),
              const Spacer(),
              Text(
                '#' + log.logId.toString(),
                style: AppTypography.labelMedium.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          Text(
            prefix + amountFormatted + ' ' + log.currencyCode,
            textDirection: TextDirection.ltr,
            style: AppTypography.headlineMedium.copyWith(
              color: amountColor,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            log.statement.trim().isNotEmpty
                ? log.statement
                : presentation.label,
            style: AppTypography.titleSmall.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
              height: 1.5,
            ),
          ),
          SizedBox(height: AppSpacing.md),
          Container(
            padding: EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.42),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الرصيد قبل الحركة',
                        style: AppTypography.labelSmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        beforeFormatted + ' ' + log.currencyCode,
                        textDirection: TextDirection.ltr,
                        style: AppTypography.titleSmall.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 18.r,
                  color: colors.primary,
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'الرصيد بعد الحركة',
                        style: AppTypography.labelSmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: 5.h),
                      Text(
                        afterFormatted + ' ' + log.currencyCode,
                        textDirection: TextDirection.ltr,
                        style: AppTypography.titleSmall.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.md),
          CustomDetailInfoSection(
            title: 'تفاصيل القيد',
            icon: Icons.receipt_long_outlined,
            children: [
              CustomDetailInfoTile(
                icon: Icons.schedule_rounded,
                label: 'التاريخ والوقت',
                value: dateFormatted,
              ),
              if (log.createdByName?.trim().isNotEmpty == true) ...[
                const CustomDetailInfoDivider(),
                CustomDetailInfoTile(
                  icon: Icons.person_outline_rounded,
                  label: 'المنفذ',
                  value: log.createdByName!,
                ),
              ],
              const CustomDetailInfoDivider(),
              CustomDetailInfoTile(
                icon: Icons.tag_rounded,
                label: 'رقم القيد',
                value: '#' + log.logId.toString(),
                onCopy: () => UrlLauncherService.copyToClipboard(
                  log.logId.toString(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
