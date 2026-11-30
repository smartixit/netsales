import 'package:flutter/material.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/cards/custom_executive_card.dart';
import 'package:netsales/widgets/cards/executive_card_header.dart';
import 'package:netsales/widgets/images/custom_avatar_badge.dart';

/// Displays the partner entity and the commercial relationship as separate concepts.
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

    return CustomExecutiveCard(
      onTap: onTap,
      header: ExecutiveCardHeader(
        leading: CustomAvatarBadge(
          imageUrl: logo,
          initials: TextFormatter.avatarInitial(name),
        ),
        title: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        subtitle: ExecutiveCardMetadata(
          icon: Icons.tag_rounded,
          child: Text(reference, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        metadata: [
          ExecutiveCardMetadata(
            icon: Icons.phone_outlined,
            child: Text(phone, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          ExecutiveCardMetadata(
            icon: Icons.person_outline_rounded,
            child: Text(
              'المالك: $owner',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ExecutiveCardMetadata(
            icon: Icons.location_on_outlined,
            child: Text(location, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          ExecutiveCardMetadata(
            icon: Icons.calendar_today_rounded,
            child: Text(link.formattedLinkedDate),
          ),
          ExecutiveCardMetadata(
            icon: Icons.link_rounded,
            child: Text('رقم الارتباط: ${link.networkPosId}'),
          ),
        ],
        badges: [
          CustomStatusBadge(
            label: 'الارتباط: ${linkStatus.label}',
            tone: linkStatus.tone,
            icon: linkStatus.icon,
            isCompact: true,
          ),
          if (entityStatus != null)
            CustomStatusBadge(
              label: 'الكيان: ${entityStatus.label}',
              tone: entityStatus.tone,
              icon: entityStatus.icon,
              isCompact: true,
            ),
        ],
        accentColor: linkStatus.tone.color(context),
      ),
      footer: actions,
    );
  }
}
