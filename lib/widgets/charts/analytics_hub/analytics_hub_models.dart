import 'package:flutter/material.dart';

/// Semantic role for analytics colors; concrete colors are resolved by the host theme.
enum AnalyticsHubColorRole {
  primary,
  secondary,
  tertiary,
  success,
  warning,
  danger,
  info,
  accent,
}

/// نقطة بيانات زمنية واحدة في مخطط مسار التدفق [CustomAnalyticsSplineChart].
class AnalyticsSeriesPoint {
  const AnalyticsSeriesPoint({
    required this.label,
    required this.periodKey,
    required this.primaryValue,
    this.secondaryValue = 0,
    this.tertiaryValue = 0,
    this.netValue = 0,
    this.count = 0,
  });

  final String label;
  final String periodKey;

  /// السلسلة الأساسية (مثل: المبيعات).
  final double primaryValue;

  /// السلسلة الثانوية (مثل: المحصّل النقدي).
  final double secondaryValue;

  /// السلسلة الثالثة (مثل: المصروفات).
  final double tertiaryValue;

  /// صافي التدفق للفترة.
  final double netValue;

  /// عدد العمليات/الفواتير في هذه النقطة.
  final int count;
}

/// شريحة واحدة في مخطط رادار الهيكل المالي [CustomAnalyticsDonutChart].
class AnalyticsDistributionSlice {
  const AnalyticsDistributionSlice({
    required this.id,
    required this.label,
    required this.amount,
    this.color,
    this.colorRole = AnalyticsHubColorRole.primary,
    required this.icon,
  });

  final String id;
  final String label;
  final double amount;

  /// Optional data-provided override; when absent, [colorRole] is theme-resolved.
  final Color? color;
  final AnalyticsHubColorRole colorRole;
  final IconData icon;
}

/// بطاقة مؤشر واحدة في شريط المؤشرات السريعة [CustomAnalyticsMetricsRibbon].
class AnalyticsRibbonMetric {
  const AnalyticsRibbonMetric({
    required this.label,
    required this.valueText,
    required this.subValueText,
    required this.icon,
    this.accentColor,
    this.colorRole = AnalyticsHubColorRole.primary,
    this.unit,
    this.badgeText,
  });

  final String label;
  final String valueText;
  final String subValueText;
  final IconData icon;

  /// Optional data-provided override; when absent, [colorRole] is theme-resolved.
  final Color? accentColor;
  final AnalyticsHubColorRole colorRole;
  final String? unit;
  final String? badgeText;
}

/// خيار فترة زمنية في شريط الفلترة [CustomAnalyticsDateFilterBar].
class AnalyticsDatePresetOption {
  const AnalyticsDatePresetOption({
    required this.id,
    required this.label,
    required this.icon,
    this.isCustomRange = false,
  });

  final String id;
  final String label;
  final IconData icon;
  final bool isCustomRange;
}

/// إعدادات التخصيص الشاملة لمكوّن [CustomAnalyticsHubCard].
class AnalyticsHubConfig {
  const AnalyticsHubConfig({
    this.sectionTitle = 'التحليلات والمؤشرات المالية',
    this.showLiveBadge = true,
    this.flowTabTitle = 'مسار التدفق',
    this.flowTabSubtitle = 'مبيعات ومصروفات',
    this.donutTabTitle = 'رادار التحصيل',
    this.donutTabSubtitle = 'توزيع الهيكل المالي',
    this.unitLabel = 'ر.ي',
    this.primarySeriesLabel = 'المبيعات',
    this.secondarySeriesLabel = 'المحصّل',
    this.tertiarySeriesLabel = 'المصروفات',
    this.netSeriesLabel = 'صافي التدفق',
    this.donutCenterPrimaryLabel = 'نسبة التحصيل',
    this.donutEmptyMessage = 'لا توجد حركات مالية مسجلة لهذه الفترة',
    this.splineEmptyMessage = 'لا توجد بيانات مسجلة في هذه الفترة المحددة',
    this.customRangePickerTitle = 'تحديد فترة التحليلات',
  });

  final String sectionTitle;
  final bool showLiveBadge;
  final String flowTabTitle;
  final String flowTabSubtitle;
  final String donutTabTitle;
  final String donutTabSubtitle;
  final String unitLabel;
  final String primarySeriesLabel;
  final String secondarySeriesLabel;
  final String tertiarySeriesLabel;
  final String netSeriesLabel;
  final String donutCenterPrimaryLabel;
  final String donutEmptyMessage;
  final String splineEmptyMessage;
  final String customRangePickerTitle;
}
