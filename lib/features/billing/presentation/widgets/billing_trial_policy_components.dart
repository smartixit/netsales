import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/entities/billing_trial_policy_entity.dart';
import 'package:netsales/features/billing/presentation/formatters/billing_trial_policy_formatter.dart';
import 'package:netsales/widgets/cards/custom_info_list_tile.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class BillingTrialPolicyDetailRow extends StatelessWidget {
  const BillingTrialPolicyDetailRow({
    required this.label,
    required this.value,
    super.key,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 142,
            child: Text(label, style: AppTypography.bodySmall),
          ),
          Expanded(child: Text(value, style: AppTypography.bodyMedium)),
        ],
      ),
    );
  }
}

class BillingTrialPolicyNotice extends StatelessWidget {
  const BillingTrialPolicyNotice({
    required this.message,
    required this.icon,
    super.key,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: CustomSurfaceCard(
        padding: EdgeInsets.all(AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            AppSpacing.hSm,
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}

class BillingTrialAdjustmentTile extends StatelessWidget {
  const BillingTrialAdjustmentTile({
    required this.adjustment,
    super.key,
  });

  final BillingTrialAdjustmentEntity adjustment;

  @override
  Widget build(BuildContext context) {
    final previous = BillingTrialPolicyFormatter.dateTimeLabel(
      adjustment.previousTrialEnd,
    );
    final next = BillingTrialPolicyFormatter.dateTimeLabel(
      adjustment.newTrialEnd,
    );
    final reason = adjustment.reason;

    return CustomInfoListTile(
      padding: EdgeInsets.zero,
      title: Text(
        BillingTrialPolicyFormatter.adjustmentTypeLabel(
          adjustment.adjustmentType,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('نهاية التجربة السابقة: $previous'),
          Text('نهاية التجربة الجديدة: $next'),
          if (reason != null && reason.isNotEmpty) Text('السبب: $reason'),
          Text(
            'تاريخ التعديل: ${BillingTrialPolicyFormatter.dateTimeLabel(adjustment.occurredAt)}',
          ),
        ],
      ),
    );
  }
}
