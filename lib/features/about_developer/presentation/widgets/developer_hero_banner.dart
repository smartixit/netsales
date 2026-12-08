import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/about_developer/presentation/controllers/about_developer_controller.dart';
import 'package:netsales/widgets/interactions/custom_interactive_bounce.dart';
import 'package:netsales/widgets/shapes/custom_circle_shape.dart';

class DeveloperHeroBanner extends StatelessWidget {
  const DeveloperHeroBanner({super.key, required this.controller});

  final AboutDeveloperController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(gradient: colors.executiveHeroGradient),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              CustomCircleShape(left: -42.r, top: -48.r, size: 155.r),
              CustomCircleShape(right: -38.r, top: 88.h, size: 135.r),
              CustomCircleShape(left: 52.w, top: 96.h, size: 78.r),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                  56.h,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      children: [
                        _AnimatedCompanyLogo(
                          assetPath: controller.profile.logoAssetPath,
                          onTap: () => controller.copyText(
                            controller.profile.companyName,
                            label: 'اسم الشركة',
                          ),
                        ),
                        AppSpacing.vMd,
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: colors.executiveGoldAccent.withValues(
                              alpha: 0.16,
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            border: Border.all(
                              color: colors.executiveGoldAccent.withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                size: 14,
                                color: colors.executiveGoldAccent,
                              ),
                              AppSpacing.hXxs,
                              Text(
                                controller.profile.verifiedBadge,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colors.executiveGoldAccent,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AppSpacing.vSm,
                        Text(
                          controller.profile.companyName,
                          textAlign: TextAlign.center,
                          style: textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        AppSpacing.vXs,
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Text(
                            controller.profile.tagline,
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.86),
                              height: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: -30.h,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 720),
              child: _OverlappingExecutiveStrip(),
            ),
          ),
        ),
      ],
    );
  }
}

class _AnimatedCompanyLogo extends StatelessWidget {
  const _AnimatedCompanyLogo({
    required this.assetPath,
    required this.onTap,
  });

  final String assetPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final logoCard = Container(
      width: 92.r,
      height: 92.r,
      padding: EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26.r),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Colors.white.withValues(alpha: 0.24),
            Colors.white.withValues(alpha: 0.08),
          ],
        ),
        border: Border.all(
          color: colors.executiveGoldAccent.withValues(alpha: 0.65),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.r),
        child: Image.asset(
          assetPath,
          fit: BoxFit.contain,
          errorBuilder: (context, _, _) => Center(
            child: Text(
              'SX',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: colors.executiveGoldAccent,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );

    return CustomInteractiveBounce(
      onTap: onTap,
      child: logoCard
          .animate(onPlay: (controller) => controller.repeat(reverse: true))
          .moveY(
            begin: 0,
            end: -6,
            duration: 2200.ms,
            curve: Curves.easeInOutSine,
          )
          .scaleXY(
            begin: 1.0,
            end: 1.03,
            duration: 2200.ms,
            curve: Curves.easeInOutSine,
          ),
    );
  }
}

class _OverlappingExecutiveStrip extends StatelessWidget {
  const _OverlappingExecutiveStrip();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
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
            color: colors.shadow.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: _StripMetric(value: '+5 سنوات', label: 'خبرة عملية'),
          ),
          _StripDivider(color: colors.outlineVariant),
          const Expanded(
            child: _StripMetric(value: 'B2B', label: 'حلول تجارية'),
          ),
          _StripDivider(color: colors.outlineVariant),
          const Expanded(
            child: _StripMetric(value: '24/7', label: 'دعم متواصل'),
          ),
        ],
      ),
    );
  }
}

class _StripMetric extends StatelessWidget {
  const _StripMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleSmall?.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w900,
          ),
        ),
        AppSpacing.vXxs,
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _StripDivider extends StatelessWidget {
  const _StripDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: color.withValues(alpha: 0.65),
    );
  }
}
