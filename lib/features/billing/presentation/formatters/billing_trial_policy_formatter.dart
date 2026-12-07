class BillingTrialPolicyFormatter {
  const BillingTrialPolicyFormatter._();

  static String durationLabel(Map<String, dynamic> trial) {
    final value = (trial['duration_value'] as num?)?.toInt();
    final unit = trial['duration_unit']?.toString().toUpperCase();
    if (value == null || unit == null) return 'غير محددة';
    final label = switch (unit) {
      'HOUR' || 'HOURS' => 'ساعة',
      'DAY' || 'DAYS' => 'يوم',
      'WEEK' || 'WEEKS' => 'أسبوع',
      'MONTH' || 'MONTHS' => 'شهر',
      _ => unit,
    };
    return '$value $label';
  }

  static String startTriggerLabel(Map<String, dynamic> trial) =>
      switch (trial['start_trigger']?.toString().toUpperCase()) {
        'PURCHASE' => 'عند إتمام الشراء',
        'FIRST_ACTIVATION' => 'عند أول تفعيل تشغيلي',
        _ => 'حسب سياسة الخادم',
      };

  static String scopeLabel(Map<String, dynamic> trial) =>
      switch (trial['redemption_scope']?.toString().toUpperCase()) {
        'NETWORK' => 'مرة واحدة للشبكة',
        'BILLING_ACCOUNT' => 'مرة واحدة لحساب الفوترة',
        'PRODUCT' => 'مرة واحدة لكل منتج',
        _ => 'حسب سياسة الخادم',
      };

  static String eligibilityLabel(Map<String, dynamic> trial) =>
      switch (trial['eligibility_mode']?.toString().toUpperCase()) {
        'ALL' => 'جميع الحسابات المؤهلة',
        'NEW_NETWORK' => 'الشبكات الجديدة فقط',
        'NEW_BILLING_ACCOUNT' => 'حسابات الفوترة الجديدة فقط',
        _ => 'وفق تحقق الخادم',
      };

  static String endBehaviorLabel(Map<String, dynamic> trial) =>
      switch (trial['end_behavior']?.toString().toUpperCase()) {
        'CREATE_INVOICE' => 'إصدار فاتورة للدورة المدفوعة',
        'EXPIRE' => 'إنهاء الاشتراك دون تحويل مدفوع',
        _ => 'حسب سياسة الخادم',
      };

  static String remainingLabel(Map<String, dynamic> trial) {
    final end = DateTime.tryParse(trial['end_at']?.toString() ?? '');
    final now = DateTime.tryParse(trial['server_now']?.toString() ?? '');
    if (end == null || now == null) return 'غير متاح من الخادم';

    final difference = end.difference(now);
    if (difference.isNegative || difference.inSeconds == 0) {
      return 'انتهت المدة حسب وقت الخادم';
    }

    final days = difference.inDays;
    final hours = difference.inHours.remainder(24);
    if (days > 0) return '$days يوم و$hours ساعة';

    final minutes = difference.inMinutes.remainder(60);
    if (hours > 0) return '$hours ساعة و$minutes دقيقة';
    return '$minutes دقيقة';
  }

  static String dateTimeLabel(Object? value) {
    if (value == null || value.toString().isEmpty) return '—';
    return value.toString().replaceFirst('T', ' ');
  }

  static String adjustmentTypeLabel(String? value) => switch (
    value?.toUpperCase()
  ) {
    'EXTEND' => 'تمديد مدة التجربة',
    'SHORTEN' => 'تقليص مدة التجربة',
    'TERMINATE' => 'إنهاء التجربة',
    _ => value ?? 'تعديل',
  };
}
