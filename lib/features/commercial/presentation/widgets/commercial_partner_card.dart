import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/widgets/badges/custom_chip.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/cards/custom_card_info_bar.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/images/custom_avatar_badge.dart';

/// بطاقة الشريك التجاري التنفيذية بأسلوب قيد — تفصل هرمياً بين هوية الشريك وحالة العلاقة.
class CommercialPartnerCard extends StatelessWidget {
  const CommercialPartnerCard({
    super.key,
    required this.link,
    required this.onTap,
    this.isNetworkView = true,
    required this.actions,
  });

  final NetworkPosLinkEntity link;
  final VoidCallback onTap;
  final bool isNetworkView;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final linkStatus = EnumPresentationRegistry.resolveLinkStatus(
      link.isActive,
    );
    final entityStatus = isNetworkView
        ? (link.pos == null
              ? null
              : EnumPresentationRegistry.resolvePosStatus(
                  link.pos!.typedStatus,
                  serverLabel: link.pos!.statusLabel,
                ))
        : (link.network == null
              ? null
              : EnumPresentationRegistry.resolveNetworkStatus(
                  link.network!.typedStatus,
                  serverLabel: link.network!.statusLabel,
                ));

    final name = isNetworkView ? link.displayPosName : link.displayNetworkName;
    final reference = isNetworkView
        ? link.displayPosReference
        : link.displayNetworkReference;
    final phone = isNetworkView ? link.posPhone : link.networkPhone;
    final owner = isNetworkView ? link.posOwnerName : link.networkOwnerName;
    final location = isNetworkView ? link.posLocation : link.networkLocation;
    final logo = isNetworkView
        ? link.pos?.posProfileLogoUrl
        : link.network?.networkProfileLogoUrl;
    final accentColor = linkStatus.tone.resolveColor(colors);

    return CustomSurfaceCard(
      onTap: onTap,
      padding: EdgeInsets.all(AppSpacing.md),
      borderColor: accentColor.withValues(alpha: 0.35),
      backgroundColor: colors.surfaceContainerLowest,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -8.w,
            bottom: -10.h,
            child: Icon(
              isNetworkView ? Icons.storefront_rounded : Icons.hub_rounded,
              size: 64.sp,
              color: accentColor.withValues(alpha: 0.05),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomAvatarBadge(
                    imageUrl: logo,
                    initials: TextFormatter.avatarInitial(name),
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
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleSmall.copyWith(
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            AppSpacing.hXs,
                            CustomStatusBadge(
                              label: 'الارتباط: ${linkStatus.label}',
                              tone: linkStatus.tone,
                              icon: linkStatus.icon,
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
                            if (entityStatus != null)
                              CustomStatusBadge(
                                label: 'الكيان: ${entityStatus.label}',
                                tone: entityStatus.tone,
                                icon: entityStatus.icon,
                                isCompact: true,
                              ),
                            CustomChip(
                              label: owner,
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
                            CustomChip(
                              label: reference,
                              icon: Icons.tag_rounded,
                              backgroundColor: colors.surfaceContainerHigh,
                              foregroundColor: colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ],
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
                    icon: Icons.calendar_today_rounded,
                    text: 'ربط: ${link.formattedLinkedDate}',
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
              AppSpacing.vSm,
              actions,
            ],
          ),
        ],
      ),
    );
  }
}
