enum BillingSubscriptionEventType {
  trialStarted('TRIAL_STARTED', 'بدأت الفترة التجريبية'),
  subscriptionCreated('SUBSCRIPTION_CREATED', 'تم إنشاء الاشتراك'),
  trialPendingApproval('TRIAL_PENDING_APPROVAL', 'التجربة بانتظار الموافقة'),
  trialReserved('TRIAL_RESERVED', 'تم حجز أهلية التجربة'),
  zeroValueSubscriptionActivated(
    'ZERO_VALUE_SUBSCRIPTION_ACTIVATED',
    'تم تفعيل الاشتراك المجاني',
  ),
  initialInvoiceIssued('INITIAL_INVOICE_ISSUED', 'صدرت الفاتورة الأولى'),
  cancellationScheduled('CANCELLATION_SCHEDULED', 'تمت جدولة إلغاء الاشتراك'),
  subscriptionCanceled('SUBSCRIPTION_CANCELED', 'تم إلغاء الاشتراك'),
  trialStartedOnFirstActivation(
    'TRIAL_STARTED_ON_FIRST_ACTIVATION',
    'بدأت التجربة عند أول تفعيل',
  ),
  subscriptionCanceledAtPeriodEnd(
    'SUBSCRIPTION_CANCELED_AT_PERIOD_END',
    'انتهى الاشتراك عند نهاية الفترة',
  ),
  trialExpiredWithoutConversion(
    'TRIAL_EXPIRED_WITHOUT_CONVERSION',
    'انتهت التجربة دون التحويل إلى اشتراك',
  ),
  trialConvertedToFreePlan(
    'TRIAL_CONVERTED_TO_FREE_PLAN',
    'تحولت التجربة إلى الخطة المجانية',
  ),
  zeroValueRenewalSettled(
    'ZERO_VALUE_RENEWAL_SETTLED',
    'اكتمل التجديد المجاني',
  ),
  trialConversionInvoiceIssued(
    'TRIAL_CONVERSION_INVOICE_ISSUED',
    'صدرت فاتورة التحويل من التجربة',
  ),
  renewalInvoiceIssued('RENEWAL_INVOICE_ISSUED', 'صدرت فاتورة التجديد'),
  paymentRecovered('PAYMENT_RECOVERED', 'استُعيد الاشتراك بعد السداد'),
  paymentSucceeded('PAYMENT_SUCCEEDED', 'تم اعتماد سداد الاشتراك'),
  unknown('', 'حدث في دورة الاشتراك');

  const BillingSubscriptionEventType(this.wireValue, this.label);

  final String wireValue;
  final String label;

  static BillingSubscriptionEventType fromWire(String? value) {
    final normalized = value?.trim().toUpperCase();
    if (normalized == null || normalized.isEmpty) {
      return BillingSubscriptionEventType.unknown;
    }

    return BillingSubscriptionEventType.values.firstWhere(
      (event) => event.wireValue == normalized,
      orElse: () => BillingSubscriptionEventType.unknown,
    );
  }

  static String displayLabel(String? value) {
    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty) {
      return BillingSubscriptionEventType.unknown.label;
    }

    final event = fromWire(normalized);
    return event == BillingSubscriptionEventType.unknown
        ? normalized.replaceAll('_', ' ')
        : event.label;
  }
}
