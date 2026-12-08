import 'package:flutter/material.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/widgets/charts/analytics_hub/analytics_hub_models.dart';

/// Resolves generic analytics color roles against the active NetSales palette.
abstract final class AnalyticsHubColorResolver {
  static Color resolve({
    required AppColors colors,
    required AnalyticsHubColorRole role,
    Color? override,
  }) {
    if (override != null) return override;

    return switch (role) {
      AnalyticsHubColorRole.primary => colors.primary,
      AnalyticsHubColorRole.secondary => colors.secondary,
      AnalyticsHubColorRole.tertiary => colors.tertiary,
      AnalyticsHubColorRole.success => colors.success,
      AnalyticsHubColorRole.warning => colors.warning,
      AnalyticsHubColorRole.danger => colors.error,
      AnalyticsHubColorRole.info => colors.info,
      AnalyticsHubColorRole.accent => colors.purpleAccent,
    };
  }
}
