import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/about_developer/presentation/controllers/about_developer_controller.dart';
import 'package:netsales/widgets/interactions/custom_interactive_bounce.dart';

class DeveloperContactDock extends StatelessWidget {
  const DeveloperContactDock({super.key, required this.controller});

  final AboutDeveloperController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: _DockActionTile(
            label: 'واتساب',
            icon: Icons.chat_bubble_outline_rounded,
            accent: colors.primary,
            onTap: controller.openWhatsApp,
          ),
        ),
        AppSpacing.hSm,
        Expanded(
          child: _DockActionTile(
            label: 'اتصال',
            icon: Icons.phone_in_talk_outlined,
            accent: colors.skyAccent,
            onTap: controller.callSupport,
          ),
        ),
        AppSpacing.hSm,
        Expanded(
          child: _DockActionTile(
            label: 'البريد',
            icon: Icons.mail_outline_rounded,
            accent: colors.amberAccent,
            onTap: controller.sendSupportEmail,
          ),
        ),
        AppSpacing.hSm,
        Expanded(
          child: _DockActionTile(
            label: 'بطاقة QR',
            icon: Icons.qr_code_2_rounded,
            accent: colors.purpleAccent,
            onTap: controller.openQrCardSheet,
          ),
        ),
      ],
    );
  }
}

class _DockActionTile extends StatelessWidget {
  const _DockActionTile({
    required this.label,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return CustomInteractiveBounce(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.7),
          ),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 20, color: accent),
            ),
            AppSpacing.vXs,
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
