import 'package:netsales/features/billing/domain/entities/billing_plan_price_entity.dart';

class BillingPlanIntervalFormatter {
  const BillingPlanIntervalFormatter._();

  static String format(BillingPlanPriceEntity price) {
    final label = price.billingIntervalLabel.trim();
    if (label.isNotEmpty) return label;

    final interval = price.billingInterval.toUpperCase();
    const units = {
      'DAY': 'يوم',
      'WEEK': 'أسبوع',
      'MONTH': 'شهر',
      'YEAR': 'سنة',
    };
    if (interval == 'ONE_TIME') return 'دفعة واحدة';

    final unit = units[interval] ?? 'فترة';
    return price.intervalCount == 1
        ? 'كل $unit'
        : 'كل ${price.intervalCount} $unit';
  }
}
