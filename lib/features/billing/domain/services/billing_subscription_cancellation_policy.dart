import 'package:netsales/core/enums/billing_status.dart';

/// Server-authoritative eligibility for scheduling a subscription cancellation.
class BillingSubscriptionCancellationPolicy {
  const BillingSubscriptionCancellationPolicy._();

  static final RegExp _explicitOffset =
      RegExp(r'(?:Z|[+-]\d{2}:\d{2})$');

  static bool canScheduleAtPeriodEnd({
    required BillingStatus status,
    required String? currentPeriodEnd,
    required String? serverNow,
  }) {
    if (!status.canScheduleSubscriptionCancellation) return false;

    final endValue = currentPeriodEnd?.trim();
    final nowValue = serverNow?.trim();
    if (endValue == null ||
        endValue.isEmpty ||
        nowValue == null ||
        nowValue.isEmpty) {
      return false;
    }

    final serverNowInstant = DateTime.tryParse(nowValue);
    if (serverNowInstant == null) return false;

    final endHasOffset = _explicitOffset.hasMatch(endValue);
    final serverOffset = _explicitOffset.firstMatch(nowValue)?.group(0);
    if (!endHasOffset && serverOffset == null) return false;

    final normalizedEnd = endHasOffset ? endValue : '$endValue$serverOffset';
    final periodEndInstant = DateTime.tryParse(normalizedEnd);
    if (periodEndInstant == null) return false;

    return periodEndInstant.isAfter(serverNowInstant);
  }
}
