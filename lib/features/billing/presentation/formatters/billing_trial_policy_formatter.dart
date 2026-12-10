import 'package:netsales/core/enums/billing_trial_adjustment_type.dart';
import 'package:netsales/core/enums/billing_trial_duration_unit.dart';
import 'package:netsales/core/enums/billing_trial_end_behavior.dart';
import 'package:netsales/core/enums/billing_trial_eligibility_mode.dart';
import 'package:netsales/core/enums/billing_trial_redemption_scope.dart';
import 'package:netsales/core/enums/billing_trial_start_trigger.dart';
import 'package:netsales/features/billing/domain/entities/billing_trial_policy_entity.dart';

class BillingTrialPolicyFormatter {
  const BillingTrialPolicyFormatter._();

  static String durationLabel(BillingTrialPolicyEntity trial) {
    final value = trial.durationValue;
    if (value == null) return 'غير محددة';
    final unit = switch (trial.durationUnit) {
      BillingTrialDurationUnit.hour => 'ساعة',
      BillingTrialDurationUnit.day => 'يوم',
      BillingTrialDurationUnit.week => 'أسبوع',
      BillingTrialDurationUnit.month => 'شهر',
      BillingTrialDurationUnit.unknown => 'وحدة غير محددة',
    };
    return '$value $unit';
  }

  static String startTriggerLabel(BillingTrialPolicyEntity trial) =>
      switch (trial.startTrigger) {
        BillingTrialStartTrigger.purchase => 'عند إتمام الشراء',
        BillingTrialStartTrigger.firstActivation => 'عند أول تفعيل تشغيلي',
        BillingTrialStartTrigger.unknown => 'حسب سياسة الخادم',
      };

  static String scopeLabel(BillingTrialPolicyEntity trial) =>
      switch (trial.redemptionScope) {
        BillingTrialRedemptionScope.network => 'مرة واحدة للشبكة',
        BillingTrialRedemptionScope.billingAccount => 'مرة واحدة لحساب الفوترة',
        BillingTrialRedemptionScope.product => 'مرة واحدة لكل منتج',
        BillingTrialRedemptionScope.unknown => 'حسب سياسة الخادم',
      };

  static String eligibilityLabel(BillingTrialPolicyEntity trial) =>
      switch (trial.eligibilityMode) {
        BillingTrialEligibilityMode.all => 'جميع الحسابات المؤهلة',
        BillingTrialEligibilityMode.newNetwork => 'الشبكات الجديدة فقط',
        BillingTrialEligibilityMode.newBillingAccount =>
          'حسابات الفوترة الجديدة فقط',
        BillingTrialEligibilityMode.unknown => 'وفق تحقق الخادم',
      };

  static String endBehaviorLabel(BillingTrialPolicyEntity trial) =>
      switch (trial.endBehavior) {
        BillingTrialEndBehavior.createInvoice => 'إصدار فاتورة للدورة المدفوعة',
        BillingTrialEndBehavior.expire => 'إنهاء الاشتراك دون تحويل مدفوع',
        BillingTrialEndBehavior.unknown => 'حسب سياسة الخادم',
      };

  static String remainingLabel(BillingTrialPolicyEntity trial) {
    final end = trial.endAt ?? trial.end;
    final now = trial.serverNow;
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

  static String dateTimeLabel(DateTime? value) {
    if (value == null) return '—';
    return value.toString().replaceFirst('T', ' ');
  }

  static String adjustmentTypeLabel(BillingTrialAdjustmentType type) =>
      switch (type) {
        BillingTrialAdjustmentType.extend => 'تمديد مدة التجربة',
        BillingTrialAdjustmentType.shorten => 'تقليص مدة التجربة',
        BillingTrialAdjustmentType.terminate => 'إنهاء التجربة',
        BillingTrialAdjustmentType.unknown => 'تعديل',
      };
}
