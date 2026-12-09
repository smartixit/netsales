import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/features/commercial/domain/entities/network_entity.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_contact_section.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_identity_header.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_location_section.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_management_section.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_quick_actions.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';

/// Network-specific composition of the shared commercial detail components.
class NetworkDetailsContent extends StatelessWidget {
  const NetworkDetailsContent({
    super.key,
    required this.network,
    required this.errorMessage,
    required this.canViewFinancials,
    required this.canViewRelationships,
    required this.canManageMembers,
    required this.canEdit,
    required this.canDelete,
    required this.onRetry,
    required this.onCopyReference,
    required this.onCopyPhone,
    required this.onCopyEmail,
    required this.onOpenWallet,
    required this.onOpenRelationships,
    required this.onOpenMembers,
    required this.onEdit,
    required this.onDelete,
  });

  final NetworkEntity network;
  final String? errorMessage;
  final bool canViewFinancials;
  final bool canViewRelationships;
  final bool canManageMembers;
  final bool canEdit;
  final bool canDelete;
  final VoidCallback onRetry;
  final VoidCallback onCopyReference;
  final VoidCallback? onCopyPhone;
  final VoidCallback? onCopyEmail;
  final VoidCallback onOpenWallet;
  final VoidCallback onOpenRelationships;
  final VoidCallback onOpenMembers;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final actions = <CommercialEntityQuickAction>[
      if (canViewFinancials)
        CommercialEntityQuickAction(
          title: 'دفتر الأستاذ والمحفظة',
          subtitle: 'الالتزامات المالية وكشف الحساب',
          icon: Icons.account_balance_wallet_outlined,
          isPrimary: true,
          onTap: onOpenWallet,
        ),
      if (canViewRelationships)
        CommercialEntityQuickAction(
          title: 'العلاقات التجارية',
          subtitle: 'نقاط البيع المرتبطة والاتفاقيات',
          icon: Icons.hub_rounded,
          isPrimary: !canViewFinancials,
          onTap: onOpenRelationships,
        ),
      if (canManageMembers)
        CommercialEntityQuickAction(
          title: 'فريق العمل والعضويات',
          subtitle: 'إدارة الأعضاء والصلاحيات',
          icon: Icons.groups_rounded,
          onTap: onOpenMembers,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (errorMessage != null)
          CustomErrorState.compact(
            title: 'تعذر تحديث بيانات الشبكة',
            subtitle: errorMessage,
            onRetry: onRetry,
          ),
        if (errorMessage != null) AppSpacing.vMd,
        CommercialEntityIdentityHeader(
          name: network.displayName,
          reference: network.displayReference,
          logoUrl: network.networkProfileLogoUrl,
          fallbackIcon: Icons.hub_rounded,
          statusBadge: CustomStatusBadge.fromPresentation(
            EnumPresentationRegistry.resolveNetworkStatus(
              network.typedStatus,
              serverLabel: network.statusLabel,
            ),
          ),
          onCopyReference: onCopyReference,
        ),
        if (actions.isNotEmpty) ...[
          AppSpacing.vMd,
          CommercialEntityQuickActions(items: actions),
        ],
        AppSpacing.vMd,
        CommercialEntityContactSection(
          ownerName: network.displayOwnerName,
          phone: network.displayPhone,
          email: network.displayEmail,
          onCopyPhone: onCopyPhone,
          onCopyEmail: onCopyEmail,
        ),
        AppSpacing.vMd,
        CommercialEntityLocationSection(
          administrativeArea: network.displayAdministrativeArea,
          location: network.displayLocation,
          createdAt: network.formattedCreatedAt,
          updatedAt: network.formattedUpdatedAt,
        ),
        if (canEdit || canDelete) ...[
          AppSpacing.vMd,
          CommercialEntityManagementSection(
            entityLabel: 'الشبكة',
            canEdit: canEdit,
            canDelete: canDelete,
            onEdit: onEdit,
            onDelete: onDelete,
          ),
        ],
        AppSpacing.vLg,
      ],
    );
  }
}
