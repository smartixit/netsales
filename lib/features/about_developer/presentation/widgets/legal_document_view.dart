import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/about_developer/domain/entities/developer_profile_entity.dart';
import 'package:netsales/features/about_developer/presentation/mappers/developer_profile_icon_mapper.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class LegalDocumentView extends StatelessWidget {
  const LegalDocumentView({
    super.key,
    required this.document,
    required this.headerIcon,
    this.footerWidget,
  });

  final DeveloperLegalDocument document;
  final IconData headerIcon;
  final Widget? footerWidget;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xxl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: colors.executiveHeroGradient,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: 0.14),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: colors.executiveGoldAccent.withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ),
                          child: Icon(
                            headerIcon,
                            color: colors.executiveGoldAccent,
                            size: 22,
                          ),
                        ),
                        AppSpacing.hSm,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                document.title,
                                style: textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                'آخر تحديث: ${document.lastUpdated}',
                                style: textTheme.labelSmall?.copyWith(
                                  color: colors.executiveGoldAccent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.vSm,
                    Text(
                      document.subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.vMd,
              ...document.sections.map(
                (section) => Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                  child: CustomSurfaceCard(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(AppSpacing.xs),
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                              ),
                              child: Icon(
                                DeveloperProfileIconMapper.toIconData(
                                  section.icon,
                                ),
                                size: 17,
                                color: colors.primary,
                              ),
                            ),
                            AppSpacing.hSm,
                            Expanded(
                              child: Text(
                                section.title,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        AppSpacing.vSm,
                        Text(
                          section.body,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.7,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (footerWidget != null) ...[AppSpacing.vSm, footerWidget!],
            ],
          ),
        ),
      ),
    );
  }
}
