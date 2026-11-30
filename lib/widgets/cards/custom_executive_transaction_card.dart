import 'package:flutter/material.dart';
import 'package:netsales/core/presentation/enums/enum_presentation.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/cards/custom_executive_card.dart';
import 'package:netsales/widgets/cards/executive_card_header.dart';
import 'package:netsales/widgets/cards/executive_card_items_accordion.dart';
import 'package:netsales/widgets/cards/executive_metrics_strip.dart';
import 'package:netsales/widgets/cards/models/executive_card_item_data.dart';
import 'package:netsales/widgets/cards/models/executive_card_metric_data.dart';

export 'package:netsales/widgets/cards/models/executive_card_item_data.dart';
export 'package:netsales/widgets/cards/models/executive_card_metric_data.dart';

/// Transaction-specific composition retained for transaction feature cards.
///
/// New non-transaction cards should compose [CustomExecutiveCard] directly
/// with [ExecutiveCardHeader], [ExecutiveMetricsStrip], and their own content.
class CustomExecutiveTransactionCard extends StatelessWidget {
  const CustomExecutiveTransactionCard({
    super.key,
    required this.reference,
    required this.dateLabel,
    required this.partyName,
    this.partyLogoUrl,
    this.partyPhone,
    this.isPartyVerified = false,
    this.actorLabel,
    required this.statusPresentation,
    this.typePresentation,
    this.secondaryReference,
    this.onSecondaryReferenceTap,
    required this.items,
    this.itemsHeaderTitle,
    this.visibleItemNames = const [],
    required this.metrics,
    this.actions,
    required this.onTap,
    this.isExpanded = false,
    this.onToggleExpand,
  });

  final String reference;
  final String dateLabel;
  final String partyName;
  final String? partyLogoUrl;
  final String? partyPhone;
  final bool isPartyVerified;
  final String? actorLabel;
  final EnumPresentation statusPresentation;
  final EnumPresentation? typePresentation;
  final String? secondaryReference;
  final VoidCallback? onSecondaryReferenceTap;
  final List<ExecutiveCardItemData> items;
  final String? itemsHeaderTitle;
  final List<String> visibleItemNames;
  final List<ExecutiveCardMetricData> metrics;
  final Widget? actions;
  final VoidCallback onTap;
  final bool isExpanded;
  final VoidCallback? onToggleExpand;

  @override
  Widget build(BuildContext context) {
    final statusColor = statusPresentation.tone.color(context);
    final metadata = <Widget>[
      ExecutiveCardMetadata(
        icon: Icons.schedule_rounded,
        child: Text(
          dateLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption,
        ),
      ),
      if (actorLabel != null && actorLabel!.isNotEmpty)
        ExecutiveCardMetadata(
          icon: Icons.person_outline_rounded,
          child: Text(
            actorLabel!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ];

    return CustomExecutiveCard(
      onTap: onTap,
      header: ExecutiveCardHeader(
        leading: ExecutiveCardLeadingIcon(
          icon: statusPresentation.icon ?? Icons.receipt_long_rounded,
          color: statusColor,
        ),
        title: ExecutiveCardTitle(
          copyText: reference,
          trailing: secondaryReference == null
              ? null
              : InkWell(
                  onTap: onSecondaryReferenceTap,
                  borderRadius: BorderRadius.circular(6),
                  child: CustomStatusBadge(
                    label: secondaryReference!,
                    icon: Icons.receipt_rounded,
                    isCompact: true,
                    tone: SemanticTone.success,
                  ),

                  // child: Container(
                  //   decoration: BoxDecoration(
                  //     color: colors.primary.withValues(alpha: 0.1),
                  //     borderRadius: BorderRadius.circular(6),
                  //     border: Border.all(),
                  //   ),
                  //   padding: const EdgeInsets.symmetric(
                  //     horizontal: 7,
                  //     vertical: 3,
                  //   ),
                  //   child: Row(
                  //     mainAxisSize: MainAxisSize.min,
                  //     children: [
                  //       const Icon(Icons.receipt_rounded, size: 11),
                  //       const SizedBox(width: 3),
                  //       Text(
                  //         secondaryReference!,
                  //         style: Theme.of(context).textTheme.labelSmall,
                  //       ),
                  //     ],
                  //   ),
                  // ),
                ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              reference,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w900, letterSpacing: .5),
            ),
          ),
        ),
        subtitle: ExecutiveCardIdentity(
          name: partyName,
          imageUrl: partyLogoUrl,
          verified: isPartyVerified,
          details: [
            if (partyPhone != null)
              Text(
                '• $partyPhone',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        metadata: metadata,
        badges: [
          CustomStatusBadge.fromPresentation(statusPresentation),
          if (typePresentation != null)
            CustomStatusBadge.fromPresentation(typePresentation!),
        ],
        accentColor: statusColor,
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (items.isNotEmpty)
            ExecutiveCardItemsAccordion(
              items: items,
              title: itemsHeaderTitle ?? 'البنود',
              isExpanded: isExpanded,
              onToggle: onToggleExpand,
              previewLabels: visibleItemNames,
            ),
          if (items.isNotEmpty && metrics.isNotEmpty) const SizedBox(height: 8),
          if (metrics.isNotEmpty) ExecutiveMetricsStrip(metrics: metrics),
        ],
      ),
      footer: actions,
    );
  }
}
