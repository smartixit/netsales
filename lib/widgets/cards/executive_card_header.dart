import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/widgets/images/custom_avatar_badge.dart';
import 'package:netsales/widgets/interactions/custom_interactive_bounce.dart';

/// A flexible header layout assembled from caller-provided presentation slots.
class ExecutiveCardHeader extends StatelessWidget {
  const ExecutiveCardHeader({
    super.key,
    required this.title,
    this.leading,
    this.subtitle,
    this.metadata = const [],
    this.badges = const [],
    this.trailing,
    this.accentColor,
    this.padding,
  });

  final Widget title;
  final Widget? leading;
  final Widget? subtitle;
  final List<Widget> metadata;
  final List<Widget> badges;
  final Widget? trailing;
  final Color? accentColor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tint = accentColor ?? colors.primary;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: title),
            if (trailing != null) ...[
              AppSpacing.hXs,
              trailing!,
            ],
          ],
        ),
        if (subtitle != null) ...[
          AppSpacing.vXs,
          subtitle!,
        ],
        if (metadata.isNotEmpty) ...[
          AppSpacing.vXs,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: metadata,
          ),
        ],
        if (badges.isNotEmpty) ...[
          AppSpacing.vXs,
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: badges,
          ),
        ],
      ],
    );

    return Container(
      padding: padding ??
          EdgeInsetsDirectional.fromSTEB(14.r, 12.r, 14.r, 12.r),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            tint.withValues(alpha: .06),
            tint.withValues(alpha: .015),
            Colors.transparent,
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: tint.withValues(alpha: .08),
            width: 1,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (leading != null) ...[
            leading!,
            AppSpacing.hSm,
          ],
          Expanded(child: content),
        ],
      ),
    );
  }
}

/// A reusable accent icon used as a visual anchor in executive card headers.
class ExecutiveCardLeadingIcon extends StatelessWidget {
  const ExecutiveCardLeadingIcon({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
    this.iconSize = 22,
    this.radius = 14,
  });

  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [color, color.withValues(alpha: .85)],
        ),
        borderRadius: BorderRadius.circular(radius.r),
        border: Border.all(
          color: color.withValues(alpha: .40),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: .25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: iconSize.r),
    );
  }
}

/// A title slot with optional copy and trailing actions.
class ExecutiveCardTitle extends StatelessWidget {
  const ExecutiveCardTitle({
    super.key,
    required this.child,
    this.copyText,
    this.trailing,
  });

  final Widget child;
  final String? copyText;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: child),
        if (copyText != null) ...[
          AppSpacing.hXxs,
          CustomInteractiveBounce(
            onTap: () => UrlLauncherService.copyToClipboard(copyText!),
            child: Padding(
              padding: EdgeInsets.all(3.r),
              child: Icon(
                Icons.copy_rounded,
                size: 13.r,
                color: colors.onSurfaceVariant.withValues(alpha: .65),
              ),
            ),
          ),
        ],
        if (trailing != null) ...[
          AppSpacing.hXs,
          trailing!,
        ],
      ],
    );
  }
}

/// A generic person or organization identity row for a card header.
class ExecutiveCardIdentity extends StatelessWidget {
  const ExecutiveCardIdentity({
    super.key,
    required this.name,
    this.imageUrl,
    this.verified = false,
    this.details = const [],
  });

  final String name;
  final String? imageUrl;
  final bool verified;
  final List<Widget> details;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        CustomAvatarBadge(
          imageUrl: imageUrl,
          initials: TextFormatter.avatarInitial(name),
          size: AvatarBadgeSize.sm,
          customDimension: 20.r,
          hasPulse: false,
        ),
        AppSpacing.hXs,
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (verified) ...[
          SizedBox(width: 4.w),
          Icon(
            Icons.verified_rounded,
            size: 13.r,
            color: colors.emeraldDeep,
          ),
        ],
        for (final detail in details) ...[
          AppSpacing.hXs,
          Flexible(child: detail),
        ],
      ],
    );
  }
}

/// An icon and arbitrary content pair for timestamp or contextual metadata.
class ExecutiveCardMetadata extends StatelessWidget {
  const ExecutiveCardMetadata({
    super.key,
    required this.icon,
    required this.child,
    this.color,
  });

  final IconData icon;
  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 12.r,
          color: color ?? colors.onSurfaceVariant,
        ),
        AppSpacing.hXxs,
        Flexible(child: child),
      ],
    );
  }
}
