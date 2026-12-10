import 'package:flutter/material.dart';
import 'package:netsales/core/enums/billing_status.dart';
import 'package:netsales/core/enums/billing_trial_entitlement_mode.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/billing/domain/entities/billing_trial_policy_entity.dart';
import 'package:netsales/features/billing/presentation/formatters/billing_trial_policy_formatter.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_status_badge.dart';
import 'package:netsales/features/billing/presentation/widgets/billing_trial_policy_components.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/cards/custom_info_list_tile.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class BillingTrialPolicySummary extends StatelessWidget {
  const BillingTrialPolicySummary({
    required this.trial,
    this.showAdjustments = true,
    this.title = 'سياسة الفترة التجريبية',
    this.showLifecycle = true,
    super.key,
  });

  final BillingTrialPolicyEntity trial;
  final bool showAdjustments;
  final String title;
  final bool showLifecycle;

  @override
  Widget build(BuildContext context) {
    final mode = trial.entitlementMode;
    final modePresentation =
        EnumPresentationRegistry.resolveBillingTrialEntitlementMode(mode);
    final awaitingApproval =
        trial.requiresManualApproval &&
        trial.status == BillingStatus.pendingApproval;
    final awaitingActivation = trial.awaitingFirstActivation;

    return CustomSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTypography.titleSmall),
          const SizedBox(height: 8),
          if (trial.status != null)
            BillingStatusBadge(status: trial.status!.wireValue),
          const SizedBox(height: 8),
          CustomStatusBadge.fromPresentation(modePresentation),
          if (awaitingApproval)
            const BillingTrialPolicyNotice(
              message:
                  'طلب التجربة بانتظار موافقة المنصة؛ لا تُمنح المزايا التجريبية قبل الموافقة.',
              icon: Icons.hourglass_top_rounded,
            ),
          if (awaitingActivation)
            const BillingTrialPolicyNotice(
              message:
                  'التجربة محجوزة ومعتمدة، ويبدأ عدادها عند أول تفعيل تشغيلي.',
              icon: Icons.play_circle_outline_rounded,
            ),
          BillingTrialPolicyDetailRow(
            label: 'مدة التجربة',
            value: BillingTrialPolicyFormatter.durationLabel(trial),
          ),
          BillingTrialPolicyDetailRow(
            label: 'بداية التجربة',
            value: BillingTrialPolicyFormatter.startTriggerLabel(trial),
          ),
          BillingTrialPolicyDetailRow(
            label: 'نطاق استخدام التجربة',
            value: BillingTrialPolicyFormatter.scopeLabel(trial),
          ),
          BillingTrialPolicyDetailRow(
            label: 'أهلية التجربة',
            value: BillingTrialPolicyFormatter.eligibilityLabel(trial),
          ),
          BillingTrialPolicyDetailRow(
            label: 'الموافقة اليدوية',
            value: trial.requiresManualApproval ? 'مطلوبة' : 'غير مطلوبة',
          ),
          BillingTrialPolicyDetailRow(
            label: 'السلوك عند الانتهاء',
            value: BillingTrialPolicyFormatter.endBehaviorLabel(trial),
          ),
          if (showLifecycle) ...[
            BillingTrialPolicyDetailRow(
              label: 'تاريخ البدء',
              value: BillingTrialPolicyFormatter.dateTimeLabel(
                trial.start ?? trial.startAt,
              ),
            ),
            BillingTrialPolicyDetailRow(
              label: 'تاريخ الانتهاء',
              value: BillingTrialPolicyFormatter.dateTimeLabel(
                trial.end ?? trial.endAt,
              ),
            ),
            BillingTrialPolicyDetailRow(
              label: 'الوقت المتبقي',
              value: BillingTrialPolicyFormatter.remainingLabel(trial),
            ),
          ],
          if (mode == BillingTrialEntitlementMode.restricted) ...[
            const SizedBox(height: 8),
            Text(
              'المزايا المسموحة خلال التجربة',
              style: AppTypography.titleSmall,
            ),
            if (trial.allowedFeatures.isEmpty)
              const Text('لم يحدد الخادم مزايا مقيدة بالاسم.')
            else
              for (final feature in trial.allowedFeatures)
                CustomInfoListTile(
                  minHeight: 34,
                  padding: EdgeInsets.zero,
                  leading: const Icon(Icons.check_circle_outline_rounded),
                  title: Text(feature),
                ),
          ],
          if (showAdjustments && trial.adjustments.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('سجل تعديلات التجربة', style: AppTypography.titleSmall),
            for (final adjustment in trial.adjustments)
              BillingTrialAdjustmentTile(adjustment: adjustment),
          ],
        ],
      ),
    );
  }
}
