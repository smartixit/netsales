import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_executive_card.dart';
import 'package:netsales/widgets/cards/executive_card_header.dart';
import 'package:netsales/widgets/images/custom_avatar_badge.dart';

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
    this.onTap,
    this.onRestore,
  });
  final String displayName, reference, ownerName, phone, location;
  final String? logoUrl;
  final EnumPresentation status;
  final bool isArchived, isRestoring;
  final VoidCallback? onTap, onRestore;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: CustomExecutiveCard(
        onTap: isArchived ? null : onTap,
        header: ExecutiveCardHeader(
          leading: CustomAvatarBadge(
            imageUrl: logoUrl,
            initials: TextFormatter.avatarInitial(displayName),
          ),
          title: Text(
            displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          subtitle: ExecutiveCardMetadata(
            icon: Icons.tag_rounded,
            child: Text(
              reference,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          metadata: [
            ExecutiveCardMetadata(
              icon: Icons.person_outline_rounded,
              child: Text(
                'المالك: $ownerName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ExecutiveCardMetadata(
              icon: Icons.phone_outlined,
              child: Text(phone, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            ExecutiveCardMetadata(
              icon: Icons.location_on_outlined,
              child: Text(
                location,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          badges: [
            CustomStatusBadge.fromPresentation(status, isCompact: true),
            if (isArchived)
              const CustomStatusBadge(
                label: 'ضمن الأرشيف',
                tone: SemanticTone.neutral,
                icon: Icons.archive_outlined,
                isCompact: true,
              ),
          ],
          trailing: isArchived
              ? null
              : Icon(
                  Icons.chevron_left_rounded,
                  color: colors.onSurfaceVariant,
                  size: 22.r,
                ),
        ),
        footer: isArchived && onRestore != null
            ? Align(
                alignment: AlignmentDirectional.centerEnd,
                child: CustomButton.secondary(
                  text: 'استعادة',
                  prefix: Icons.restore_rounded,
                  onPressed: isRestoring ? null : onRestore,
                ),
              )
            : null,
      ),
    );
  }
}
