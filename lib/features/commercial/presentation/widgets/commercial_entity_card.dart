import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/widgets/badges/custom_chip.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_card_info_bar.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/images/custom_avatar_badge.dart';

/// بطاقة الكيان التجاري التنفيذية بأسلوب قيد (شبكة / نقطة بيع).
class CommercialEntityCard extends StatelessWidget {
  const CommercialEntityCard({
    super.key,
    required this.displayName,
    required this.reference,
    required this.logoUrl,
    required this.ownerName,
    required this.phone,
    required this.location,
    required this.status,
    required this.isArchived,
    required this.isRestoring,
    this.watermarkIcon = Icons.business_rounded,
    this.onTap,
    this.onRestore,
  });

  final String displayName;
  final String reference;
  final String? logoUrl;
  final String ownerName;
  final String phone;
  final String location;
  final EnumPresentation status;
  final bool isArchived;
  final bool isRestoring;
  final IconData watermarkIcon;
  final VoidCallback? onTap;
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final toneColor = isArchived
        ? colors.onSurfaceVariant
        : status.tone.resolveColor(colors);

    return CustomSurfaceCard(
      onTap: isArchived ? null : onTap,
      padding: EdgeInsets.all(AppSpacing.md),
      borderColor: isArchived
          ? colors.outlineVariant.withValues(alpha: 0.4)
          : toneColor.withValues(alpha: 0.32),
      backgroundColor: colors.surfaceContainerLowest,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -8.w,
            bottom: -10.h,
            child: Icon(
              watermarkIcon,
              size: 64.sp,
              color: toneColor.withValues(alpha: 0.05),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomAvatarBadge(
                    imageUrl: logoUrl,
                    initials: TextFormatter.avatarInitial(displayName),
                  ),
                  AppSpacing.hMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleSmall.copyWith(
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            AppSpacing.hXs,
                            CustomStatusBadge.fromPresentation(
                              status,
                              showDot: true,
                              isCompact: true,
                            ),
                          ],
                        ),
                        AppSpacing.vXs,
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            if (isArchived)
                              CustomChip(
                                label: 'ضمن الأرشيف',
                                icon: Icons.archive_outlined,
                                backgroundColor: colors.surfaceContainerHigh,
                                foregroundColor: colors.onSurfaceVariant,
                              ),
                            CustomChip(
                              label: 'المالك: $ownerName',
                              icon: Icons.person_outline_rounded,
                              backgroundColor:
                                  colors.primary.withValues(alpha: 0.08),
                              foregroundColor: colors.primary,
                            ),
                            if (location.trim().isNotEmpty)
                              CustomChip(
                                label: location,
                                icon: Icons.location_on_outlined,
                                backgroundColor: colors.surfaceContainerHigh,
                                foregroundColor: colors.onSurfaceVariant,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!isArchived)
                    Padding(
                      padding: EdgeInsetsDirectional.only(start: AppSpacing.xs),
                      child: Icon(
                        Icons.chevron_left_rounded,
                        color: colors.onSurfaceVariant,
                        size: 20.r,
                      ),
                    ),
                ],
              ),
              AppSpacing.vSm,
              CustomCardInfoBar(
                items: [
                  CustomCardInfoItem(
                    icon: Icons.phone_outlined,
                    text: phone,
                    color: colors.primary,
                  ),
                  CustomCardInfoItem(
                    icon: Icons.tag_rounded,
                    text: reference,
                    isMonospace: true,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
              if (isArchived && onRestore != null) ...[
                AppSpacing.vSm,
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: CustomButton.secondary(
                    text: 'استعادة',
                    prefix: Icons.restore_rounded,
                    size: AppButtonSize.small,
                    loading: isRestoring,
                    onPressed: isRestoring ? null : onRestore,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
