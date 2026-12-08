import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:netsales/core/constants/app_radius.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/interactions/custom_interactive_bounce.dart';
import 'package:rolling_number/rolling_number.dart';

/// Reusable integer stepper for bounded and unbounded numeric settings.
///
/// The widget is presentation-only: the owner supplies the current value and
/// receives the next value through [onChanged]. It owns no mutable state.
class CustomNumericStepper extends StatelessWidget {
  const CustomNumericStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.minValue = 0,
    this.maxValue,
    this.step = 1,
    this.unitLabel,
    this.semanticLabel = 'القيمة',
    this.incrementTooltip = 'زيادة القيمة',
    this.decrementTooltip = 'إنقاص القيمة',
    this.enabled = true,
  }) : assert(step > 0),
       assert(maxValue == null || maxValue >= minValue),
       assert(value >= minValue),
       assert(maxValue == null || value <= maxValue);

  final int value;
  final ValueChanged<int> onChanged;
  final int minValue;
  final int? maxValue;
  final int step;
  final String? unitLabel;
  final String semanticLabel;
  final String incrementTooltip;
  final String decrementTooltip;
  final bool enabled;

  // Keep integer changes exact on both the Dart VM and JavaScript runtimes.
  static const int _maxSafeInteger = 9007199254740991;

  @override
  Widget build(BuildContext context) {
    final canDecrement = enabled && value - step >= minValue;
    final effectiveMaximum = maxValue ?? _maxSafeInteger;
    final canIncrement = enabled && value <= effectiveMaximum - step;
    final colors = context.colors;

    return Semantics(
      container: true,
      label: semanticLabel,
      value: unitLabel == null ? value.toString() : '$value $unitLabel',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _StepperAction(
            icon: Icons.remove_rounded,
            tooltip: decrementTooltip,
            enabled: canDecrement,
            onTap: canDecrement ? () => onChanged(value - step) : null,
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.94,
                          end: 1,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: RollingNumber(
                      value: value.toString(),
                      key: ValueKey<int>(value),
                      textAlign: TextAlign.center,
                      style: AppTypography.headlineSmall.copyWith(
                        color: enabled
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                        fontWeight: AppTypography.bold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (unitLabel != null) ...[
                    AppSpacing.vXxs,
                    Text(
                      unitLabel!,
                      textAlign: TextAlign.center,
                      style: AppTypography.titleSmall.copyWith(
                        color: enabled
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          _StepperAction(
            icon: Icons.add_rounded,
            tooltip: incrementTooltip,
            enabled: canIncrement,
            onTap: canIncrement ? () => onChanged(value + step) : null,
          ),
        ],
      ),
    );
  }
}

class _StepperAction extends StatelessWidget {
  const _StepperAction({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: tooltip,
        child: CustomInteractiveBounce(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              color: enabled
                  ? colors.surface
                  : colors.surfaceContainerHighest.withValues(alpha: 0.55),
              borderRadius: AppRadius.mdRadius,
              border: Border.all(
                color: enabled
                    ? colors.outlineVariant.withValues(alpha: 0.72)
                    : colors.outlineVariant.withValues(alpha: 0.35),
              ),
              boxShadow: enabled
                  ? [
                      BoxShadow(
                        color: colors.shadow.withValues(alpha: 0.045),
                        blurRadius: 8.r,
                        offset: Offset(0, 2.r),
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              icon,
              size: 21.r,
              color: enabled ? colors.onSurface : colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
