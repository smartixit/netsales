import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/about_developer/presentation/controllers/about_developer_controller.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class DeveloperInfoCard extends StatelessWidget {
  const DeveloperInfoCard({super.key, required this.controller});

  final AboutDeveloperController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  Icons.contact_support_outlined,
                  size: 18,
                  color: colors.primary,
                ),
              ),
              AppSpacing.hSm,
              Text(
                'بيانات التواصل الرسمية',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          AppSpacing.vSm,
          _ContactInfoRow(
            icon: Icons.phone_outlined,
            label: 'رقم الدعم والواتساب',
            value: controller.profile.phone,
            isLtr: true,
            onCopy: () => controller.copyText(
              controller.profile.phone,
              label: 'رقم الدعم الفني',
            ),
          ),
          Divider(color: colors.outlineVariant.withValues(alpha: 0.5)),
          _ContactInfoRow(
            icon: Icons.email_outlined,
            label: 'البريد الإلكتروني',
            value: controller.profile.email,
            isLtr: true,
            onCopy: () => controller.copyText(
              controller.profile.email,
              label: 'البريد الإلكتروني',
            ),
          ),
          Divider(color: colors.outlineVariant.withValues(alpha: 0.5)),
          _ContactInfoRow(
            icon: Icons.schedule_rounded,
            label: 'ساعات الدعم الفني',
            value: controller.profile.supportHours,
            isLtr: false,
          ),
        ],
      ),
    );
  }
}

class _ContactInfoRow extends StatelessWidget {
  const _ContactInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.isLtr,
    this.onCopy,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isLtr;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colors.onSurfaceVariant),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                AppSpacing.vXxs,
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    value,
                    textDirection: isLtr ? TextDirection.ltr : null,
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (onCopy != null) ...[
            AppSpacing.hSm,
            InkWell(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              onTap: onCopy,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  'نسخ',
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
