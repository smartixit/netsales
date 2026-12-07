import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_agreement_entity.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_pos_lifecycle_controller.dart';
import 'package:netsales/features/commercial/presentation/flows/network_pos_lifecycle_presentation_coordinator.dart';
import 'package:netsales/widgets/badges/custom_chip.dart';
import 'package:netsales/widgets/badges/custom_status_badge.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/sheets/custom_bottom_sheet.dart';

class AgreementDetailSheet extends StatelessWidget {
  const AgreementDetailSheet({
    super.key,
    required this.controller,
    required this.agreement,
  });

  final NetworkPosLifecycleController controller;
  final NetworkPosAgreementEntity agreement;

  static Future<void> show({
    required NetworkPosLifecycleController controller,
    required NetworkPosAgreementEntity agreement,
  }) {
    return CustomBottomSheet.show<void>(
      title: agreement.title,
      subtitle: agreement.reference ?? 'اتفاقية تجارية #${agreement.agreementId}',
      leadingIcon: Icons.description_outlined,
      scrollable: true,
      maxHeightFactor: 0.85,
      child: AgreementDetailSheet(
        controller: controller,
        agreement: agreement,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final coordinator = NetworkPosLifecyclePresentationCoordinator(controller);
    final validityCode = agreement.validityState ?? agreement.status;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            CustomStatusBadge(
              label: controller.agreementValidityLabel(validityCode),
              tone: controller.agreementValidityTone(validityCode),
              isCompact: true,
            ),
            CustomChip(label: 'الإصدار ${agreement.version}'),
            if (agreement.reference != null && agreement.reference!.isNotEmpty)
              CustomChip(label: 'مرجع: ${agreement.reference}'),
          ],
        ),
        AppSpacing.vMd,
        _AgreementDateBox(
          startsAt: agreement.startsAt ?? 'فوري',
          endsAt: agreement.endsAt ?? 'مفتوح',
        ),
        AppSpacing.vMd,
        Text(
          'بنود وشروط الاتفاقية',
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        AppSpacing.vXs,
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: SelectableText(
            agreement.terms,
            style: textTheme.bodyMedium?.copyWith(
              height: 1.7,
              color: colors.onSurface,
            ),
          ),
        ),
        if (controller.canManageAgreements &&
            (agreement.isDraft || agreement.isActive)) ...[
          AppSpacing.vLg,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (agreement.isDraft)
                CustomButton.secondary(
                  text: 'تعديل المسودة',
                  prefix: Icons.edit_outlined,
                  onPressed: () {
                    Get.back<void>();
                    coordinator.openDraftEditor(agreement: agreement);
                  },
                ),
              if (agreement.isDraft)
                CustomButton.primary(
                  text: 'اعتماد الاتفاقية',
                  prefix: Icons.verified_outlined,
                  onPressed: () {
                    Get.back<void>();
                    coordinator.activate(agreement);
                  },
                ),
              if (agreement.isActive)
                CustomButton.secondary(
                  text: 'إنهاء الاتفاقية',
                  prefix: Icons.stop_circle_outlined,
                  onPressed: () {
                    Get.back<void>();
                    coordinator.terminate(agreement);
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _AgreementDateBox extends StatelessWidget {
  const _AgreementDateBox({required this.startsAt, required this.endsAt});

  final String startsAt;
  final String endsAt;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.primary.withValues(alpha: 0.14)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _DateColumn(
              icon: Icons.play_circle_outline,
              label: 'تاريخ البداية',
              value: startsAt,
            ),
          ),
          Container(
            width: 1,
            height: 28,
            color: colors.outlineVariant.withValues(alpha: 0.6),
          ),
          AppSpacing.hSm,
          Expanded(
            child: _DateColumn(
              icon: Icons.event_busy_outlined,
              label: 'تاريخ الانتهاء',
              value: endsAt,
            ),
          ),
        ],
      ),
    );
  }
}

class _DateColumn extends StatelessWidget {
  const _DateColumn({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Icon(icon, size: 16, color: colors.primary),
        AppSpacing.hXs,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
