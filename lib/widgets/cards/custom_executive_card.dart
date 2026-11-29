import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/widgets/interactions/custom_interactive_bounce.dart';

/// A composable executive surface for records, people, entities, and transactions.
///
/// This widget owns only the shared card surface and spacing. Its header,
/// content, and footer remain caller-owned presentation, keeping business
/// terminology and feature-specific layout out of the shared design system.
class CustomExecutiveCard extends StatelessWidget {
  const CustomExecutiveCard({
    super.key,
    this.header,
    this.content,
    this.footer,
    this.onTap,
    this.contentPadding,
    this.footerSpacing,
    this.radius,
  });

  final Widget? header;
  final Widget? content;
  final Widget? footer;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? contentPadding;
  final double? footerSpacing;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final cardRadius = radius ?? 24.r;

    return CustomInteractiveBounce(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(cardRadius),
          border: Border.all(
            color: colors.primary.withValues(alpha: .15),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.emeraldDeep.withValues(alpha: .065),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: .025),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ?header,
            if (content != null || footer != null)
              Padding(
                padding: contentPadding ??
                    EdgeInsets.fromLTRB(14.r, 12.r, 14.r, 14.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ?content,
                    if (content != null && footer != null)
                      SizedBox(height: footerSpacing ?? AppSpacing.vSm),
                    ?footer,
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
