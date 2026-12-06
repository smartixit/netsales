import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/enums/invoice_payment_status.dart';
import 'package:netsales/core/enums/receivable_aging_bucket.dart';
import 'package:netsales/core/enums/request_status.dart';
import 'package:netsales/core/enums/sale_type.dart';
import 'package:netsales/core/enums/wallet_operation_type.dart';
import 'package:netsales/core/presentation/enums/enum_presentation.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/amount_formatter.dart';
import 'package:netsales/core/utils/date_formatter.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_record.dart';
import 'package:netsales/features/reports/domain/entities/operational_report_type.dart';
import 'package:netsales/features/reports/presentation/widgets/operational_report_record_detail_sheet.dart';
import 'package:netsales/features/reports/presentation/mappers/operational_report_record_card_mapper.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/cards/custom_card_info_bar.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class OperationalReportRecordCard extends StatelessWidget {
  const OperationalReportRecordCard({
    required this.record,
    required this.type,
    required this.currencyCode,
    required this.columnLabels,
    super.key,
  });

  final OperationalReportRecord record;
  final OperationalReportType type;
  final String currencyCode;
  final Map<String, String> columnLabels;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final descriptor = OperationalReportRecordCardMapper.map(
      record: record,
      type: type,
      currencyCode: currencyCode,
    );
    final statusPresentation = descriptor.statusPresentation;
    final toneColor = statusPresentation.tone.resolveColor(colors);

    return CustomSurfaceCard(
      onTap: () => OperationalReportRecordDetailSheet.show(
        context,
        record: record,
        title: descriptor.party,
        columnLabels: columnLabels,
      ),
      padding: EdgeInsets.all(AppSpacing.md),
      borderColor: toneColor.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34.r,
                height: 34.r,
                decoration: BoxDecoration(
                  color: toneColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  statusPresentation.icon ?? Icons.receipt_long_rounded,
                  size: 17.r,
                  color: toneColor,
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      descriptor.party,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleSmall.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      descriptor.reference,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.hXs,
              CustomStatusBadge.fromPresentation(
                statusPresentation,
                isCompact: true,
                showDot: true,
              ),
            ],
          ),
          AppSpacing.vSm,
          Row(
            children: [
              Expanded(
                child: Text(
                  descriptor.detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              AppSpacing.hSm,
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  descriptor.amount,
                  maxLines: 1,
                  style: AppTypography.titleMedium.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.vSm,
          CustomCardInfoBar(
            items: [
              CustomCardInfoItem(
                icon: Icons.calendar_today_outlined,
                text: descriptor.date,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
