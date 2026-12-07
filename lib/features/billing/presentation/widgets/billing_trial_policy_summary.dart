import 'package:flutter/material.dart';
import 'package:netsales/core/enums/billing_trial_entitlement_mode.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/themes/app_typography.dart';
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

  final Map<String, dynamic> trial;
  final bool showAdjustments;
  final String title;
  final bool showLifecycle;

  @override
  Widget build(BuildContext context) {
    final status = trial['status']?.toString();
    final mode = BillingTrialEntitlementMode.fromWire(
      trial['entitlement_mode']?.toString(),
    );
    final modePresentation =
        EnumPresentationRegistry.resolveBillingTrialEntitlementMode(mode);
    final awaitingApproval =
        trial['requires_manual_approval'] == true &&
        status == 'PENDING_APPROVAL';
    final awaitingActivation = trial['awaiting_first_activation'] == true;
    final adjustments = trial['adjustments'] is List
        ? (trial['adjustments'] as List)
              .whereType<Map<String, dynamic>>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList(growable: false)
        : const <Map<String, dynamic>>[];
    final rawEntitlementConfig = trial['entitlement_config'];
    final entitlementConfig = rawEntitlementConfig is Map
        ? Map<String, dynamic>.from(rawEntitlementConfig)
        : const <String, dynamic>{};
    final rawAllowedFeatures =
        trial['allowed_features'] ?? entitlementConfig['allowed_features'];
    final allowedFeatures = rawAllowedFeatures is List
        ? rawAllowedFeatures.map((item) => item.toString()).toList(
            growable: false,
          )
        : const <String>[];

    return CustomSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTypography.titleSmall),
          const SizedBox(height: 8),
          if (status != null) BillingStatusBadge(status: status),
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
            value: trial['requires_manual_approval'] == true
                ? 'مطلوبة'
                : 'غير مطلوبة',
          ),
          BillingTrialPolicyDetailRow(
            label: 'السلوك عند الانتهاء',
            value: BillingTrialPolicyFormatter.endBehaviorLabel(trial),
          ),
          if (showLifecycle) ...[
            BillingTrialPolicyDetailRow(
              label: 'تاريخ البدء',
              value: BillingTrialPolicyFormatter.dateTimeLabel(
                trial['start'],
              ),
            ),
            BillingTrialPolicyDetailRow(
              label: 'تاريخ الانتهاء',
              value: BillingTrialPolicyFormatter.dateTimeLabel(trial['end']),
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
            if (allowedFeatures.isEmpty)
              const Text('لم يحدد الخادم مزايا مقيدة بالاسم.')
            else
              for (final feature in allowedFeatures)
                CustomInfoListTile(
                  minHeight: 34,
                  padding: EdgeInsets.zero,
                  leading: const Icon(Icons.check_circle_outline_rounded),
                  title: Text(feature),
                ),
          ],
          if (showAdjustments && adjustments.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('سجل تعديلات التجربة', style: AppTypography.titleSmall),
            for (final adjustment in adjustments)
              BillingTrialAdjustmentTile(adjustment: adjustment),
          ],
        ],
      ),
    );
  }
}
