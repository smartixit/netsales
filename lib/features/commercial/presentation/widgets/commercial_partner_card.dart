import 'package:flutter/material.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/cards/custom_executive_card.dart';
import 'package:netsales/widgets/cards/executive_card_header.dart';
import 'package:netsales/widgets/cards/executive_metrics_strip.dart';
import 'package:netsales/widgets/cards/models/executive_card_metric_data.dart';

/// Commercial partner card composed from shared executive card primitives.
class CommercialPartnerCard extends StatelessWidget {
  const CommercialPartnerCard({
    super.key,
    required this.link,
    required this.onTap,
    this.isNetworkView = true,
    this.isExpanded = false,
    this.onToggleExpand,
    required this.actions,
  });

  final NetworkPosLinkEntity link;
  final VoidCallback onTap;
  final bool isNetworkView;
  final bool isExpanded;
  final VoidCallback? onToggleExpand;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final status = EnumPresentationRegistry.resolveLinkStatus(link.isActive);
    final partnerStatus = isNetworkView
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

    final reference = isNetworkView
        ? link.displayPosReference
        : link.displayNetworkReference;
    final name = isNetworkView ? link.displayPosName : link.displayNetworkName;
    final phone = isNetworkView ? link.posPhone : link.networkPhone;
    final logo = isNetworkView
        ? link.pos?.posProfileLogoUrl
        : link.network?.networkProfileLogoUrl;
    final location = isNetworkView ? link.posLocation : link.networkLocation;
    final owner = isNetworkView ? link.posOwnerName : link.networkOwnerName;

    return CustomExecutiveCard(
      onTap: onTap,
      header: ExecutiveCardHeader(
        title: Text(
          reference,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: .4,
          ),
        ),
        subtitle: ExecutiveCardIdentity(
          name: name,
          imageUrl: logo,
          verified: link.isActive,
          details: [
            Text(
              phone,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        metadata: [
          ExecutiveCardMetadata(
            icon: Icons.calendar_today_rounded,
            child: Text(link.formattedLinkedDate),
          ),
          ExecutiveCardMetadata(
            icon: Icons.link_rounded,
            child: Text('ارتباط #${link.networkPosId}'),
          ),
          ExecutiveCardMetadata(
            icon: Icons.business_outlined,
            child: Text(
              isNetworkView ? 'نقطة بيع مرتبطة' : 'مزود شبكة معتمد',
            ),
          ),
        ],
        badges: [
          CustomStatusBadge.fromPresentation(status),
          if (partnerStatus != null)
            CustomStatusBadge.fromPresentation(partnerStatus),
        ],
        accentColor: status.tone.color(context),
      ),
      content: ExecutiveMetricsStrip(
        metrics: [
          ExecutiveCardMetricData(label: 'الموقع الجغرافي', value: location),
          ExecutiveCardMetricData(label: 'المسؤول المباشر', value: owner),
          ExecutiveCardMetricData(
            label: 'حالة الارتباط',
            value: status.label,
            isEmphasized: true,
            textColor: link.isActive
                ? colors.primary
                : colors.onSurfaceVariant,
          ),
        ],
      ),
      footer: actions,
    );
  }
}
