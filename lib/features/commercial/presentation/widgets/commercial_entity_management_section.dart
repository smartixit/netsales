import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

/// Permission-aware management actions for a commercial entity.
class CommercialEntityManagementSection extends StatelessWidget {
  const CommercialEntityManagementSection({
    super.key,
    required this.entityLabel,
    required this.canEdit,
    required this.canDelete,
    required this.onEdit,
    required this.onDelete,
  });

  final String entityLabel;
  final bool canEdit;
  final bool canDelete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    if (!canEdit && !canDelete) return const SizedBox.shrink();

    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'إدارة $entityLabel',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          AppSpacing.vSm,
          if (canEdit)
            CustomButton.secondary(
              text: 'تحديث البيانات',
              prefix: Icons.edit_outlined,
              onPressed: onEdit,
            ),
          if (canEdit && canDelete) AppSpacing.vSm,
          if (canDelete)
            CustomButton.danger(
              text: 'نقل إلى المحذوفات',
              prefix: Icons.delete_outline_rounded,
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}
