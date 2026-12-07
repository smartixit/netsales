/// Stable wire identifiers for billing subscription lifecycle events.
enum BillingSubscriptionEventType {
  trialStarted('TRIAL_STARTED'),
  subscriptionCreated('SUBSCRIPTION_CREATED'),
  trialPendingApproval('TRIAL_PENDING_APPROVAL'),
  trialReserved('TRIAL_RESERVED'),
  zeroValueSubscriptionActivated('ZERO_VALUE_SUBSCRIPTION_ACTIVATED'),
  initialInvoiceIssued('INITIAL_INVOICE_ISSUED'),
  cancellationScheduled('CANCELLATION_SCHEDULED'),
  subscriptionCanceled('SUBSCRIPTION_CANCELED'),
  trialStartedOnFirstActivation('TRIAL_STARTED_ON_FIRST_ACTIVATION'),
  subscriptionCanceledAtPeriodEnd('SUBSCRIPTION_CANCELED_AT_PERIOD_END'),
  trialExpiredWithoutConversion('TRIAL_EXPIRED_WITHOUT_CONVERSION'),
  trialConvertedToFreePlan('TRIAL_CONVERTED_TO_FREE_PLAN'),
  zeroValueRenewalSettled('ZERO_VALUE_RENEWAL_SETTLED'),
  trialConversionInvoiceIssued('TRIAL_CONVERSION_INVOICE_ISSUED'),
  renewalInvoiceIssued('RENEWAL_INVOICE_ISSUED'),
  paymentRecovered('PAYMENT_RECOVERED'),
  paymentSucceeded('PAYMENT_SUCCEEDED'),
  unknown('');

  const BillingSubscriptionEventType(this.wireValue);

  final String wireValue;

  /// Wire values are case-sensitive; unknown values remain available on the entity.
  static BillingSubscriptionEventType fromWire(String? rawValue) {
    final value = rawValue?.trim();
    if (value == null || value.isEmpty) {
      return BillingSubscriptionEventType.unknown;
    }

    return BillingSubscriptionEventType.values.firstWhere(
      (event) => event.wireValue == value,
      orElse: () => BillingSubscriptionEventType.unknown,
    );
  }
}
