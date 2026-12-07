class BillingPlanIntervalFormatter {
  const BillingPlanIntervalFormatter._();

  static String format(Map<String, dynamic> price) {
    final serverLabel = price['billing_interval_label']?.toString().trim();
    if (serverLabel != null && serverLabel.isNotEmpty) return serverLabel;

    final interval = price['billing_interval']?.toString().toUpperCase();
    final count = (price['interval_count'] as num?)?.toInt() ?? 1;
    const units = {
      'DAY': 'يوم',
      'WEEK': 'أسبوع',
      'MONTH': 'شهر',
      'YEAR': 'سنة',
    };

    if (interval == 'ONE_TIME') return 'دفعة واحدة';

    final unit = units[interval] ?? 'فترة';
    return count == 1 ? 'كل $unit' : 'كل $count $unit';
  }
}
