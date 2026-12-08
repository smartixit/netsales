import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/features/commercial/domain/entities/pos_entity.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_contact_section.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_identity_header.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_location_section.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_management_section.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_entity_quick_actions.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';

/// POS-specific composition of the shared commercial detail components.
class PosDetailsContent extends StatelessWidget {
  const PosDetailsContent({
    super.key,
    required this.pos,
    required this.errorMessage,
    required this.canViewFinancials,
    required this.canOpenWalletStatement,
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

  final PosEntity pos;
  final String? errorMessage;
  final bool canViewFinancials;
  final bool canOpenWalletStatement;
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
      if (canOpenWalletStatement)
        CommercialEntityQuickAction(
          title: 'المحفظة وكشف الحساب',
          subtitle: 'الرصيد والحركات المالية',
          icon: Icons.account_balance_wallet_outlined,
          isPrimary: true,
          onTap: onOpenWallet,
        ),
      if (canViewRelationships)
        CommercialEntityQuickAction(
          title: 'العلاقات التجارية',
          subtitle: 'الشبكات المرتبطة والاتفاقيات',
          icon: Icons.hub_rounded,
          isPrimary: !canOpenWalletStatement,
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
            title: 'تعذر تحديث بيانات نقطة البيع',
            subtitle: errorMessage,
            onRetry: onRetry,
          ),
        if (errorMessage != null) AppSpacing.vMd,
        CommercialEntityIdentityHeader(
          name: pos.displayName,
          reference: pos.displayReference,
          logoUrl: pos.posProfileLogoUrl,
          fallbackIcon: Icons.storefront_rounded,
          statusBadge: CustomStatusBadge.fromPresentation(
            EnumPresentationRegistry.resolvePosStatus(
              pos.typedStatus,
              serverLabel: pos.statusLabel,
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
          ownerName: pos.displayOwnerName,
          phone: pos.displayPhone,
          email: pos.displayEmail,
          onCopyPhone: onCopyPhone,
          onCopyEmail: onCopyEmail,
        ),
        AppSpacing.vMd,
        CommercialEntityLocationSection(
          administrativeArea: pos.displayAdministrativeArea,
          location: pos.displayLocation,
          createdAt: pos.formattedCreatedAt,
          updatedAt: pos.formattedUpdatedAt,
        ),
        if (canEdit || canDelete) ...[
          AppSpacing.vMd,
          CommercialEntityManagementSection(
            entityLabel: 'نقطة البيع',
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
