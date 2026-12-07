import 'package:netsales/core/enums/billing_subscription_event_type.dart';
import 'package:flutter/material.dart';
import 'package:netsales/core/enums/package_discount_validity_state.dart';
import 'package:netsales/core/enums/package_discount_activation_status.dart';
import 'package:netsales/core/enums/backup_status.dart';
import 'package:netsales/core/enums/device_type.dart';
import 'package:netsales/core/enums/invoice_payment_status.dart';
import 'package:netsales/core/enums/linking_challenge_status.dart';
import 'package:netsales/core/enums/membership_status.dart';
import 'package:netsales/core/enums/request_status.dart';
import 'package:netsales/core/enums/role_key.dart';
import 'package:netsales/core/enums/role_scope.dart';
import 'package:netsales/core/enums/sale_type.dart';
import 'package:netsales/core/enums/notification_filter.dart';
import 'package:netsales/core/enums/user_device_status.dart';
import 'package:netsales/core/enums/user_session_status.dart';
import 'package:netsales/core/enums/user_status.dart';
import 'package:netsales/core/enums/accounting_status.dart';
import 'package:netsales/core/enums/wallet_operation_type.dart';
import 'package:netsales/core/presentation/enums/enum_presentation.dart';
import 'package:netsales/core/presentation/enums/semantic_tone.dart';
import 'package:netsales/core/enums/billing_status.dart';
import 'package:netsales/core/enums/billing_feature_type.dart';
import 'package:netsales/core/enums/billing_trial_entitlement_mode.dart';
import 'package:netsales/core/enums/billing_trial_adjustment_type.dart';
import 'package:netsales/core/enums/billing_trial_duration_unit.dart';
import 'package:netsales/core/enums/billing_trial_eligibility_mode.dart';
import 'package:netsales/core/enums/billing_trial_end_behavior.dart';
import 'package:netsales/core/enums/billing_trial_redemption_scope.dart';
import 'package:netsales/core/enums/billing_trial_start_trigger.dart';
import 'package:netsales/core/enums/network_status.dart';
import 'package:netsales/core/enums/notification_type.dart';
import 'package:netsales/core/enums/package_status.dart';
import 'package:netsales/core/enums/pos_status.dart';
import 'package:netsales/core/enums/receivable_aging_bucket.dart';

/// السجل المركزي الموحد لتمثيل الـ Enums بصرياً (Centralized Enum Presentation Registry)
/// هو المرجع المعتمد والوحيد لكافة واجهات التطبيق في ترجمة حالات الـ Enums إلى معانٍ بصرية
class EnumPresentationRegistry {
  EnumPresentationRegistry._();

  // ──────────────────────────────────────────────────────────────────────────
  // 1. مزود الشبكة (NetworkStatus)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveNetworkStatus(
    NetworkStatus status, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (status) {
      NetworkStatus.active => 'مفعّل',
      NetworkStatus.inactive => 'غير مفعّل',
      NetworkStatus.pending => 'قيد الانتظار',
      NetworkStatus.rejected => 'تم الرفض',
      NetworkStatus.banned => 'محظور',
      NetworkStatus.unknown => 'حالة غير معروفة',
    });

    return switch (status) {
      NetworkStatus.active => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.check_circle_rounded,
      ),
      NetworkStatus.inactive => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.pause_circle_rounded,
      ),
      NetworkStatus.pending => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.hourglass_top_rounded,
      ),
      NetworkStatus.rejected => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.cancel_rounded,
      ),
      NetworkStatus.banned => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.block_rounded,
      ),
      NetworkStatus.unknown => EnumPresentation.unknown(fallbackLabel: label),
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 2. نقطة البيع (PosStatus)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolvePosStatus(
    PosStatus status, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (status) {
      PosStatus.active => 'مفعّل',
      PosStatus.inactive => 'غير مفعّل',
      PosStatus.pending => 'قيد الانتظار',
      PosStatus.rejected => 'تم الرفض',
      PosStatus.banned => 'محظور',
      PosStatus.unknown => 'حالة غير معروفة',
    });

    return switch (status) {
      PosStatus.active => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.check_circle_rounded,
      ),
      PosStatus.inactive => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.pause_circle_rounded,
      ),
      PosStatus.pending => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.hourglass_top_rounded,
      ),
      PosStatus.rejected => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.cancel_rounded,
      ),
      PosStatus.banned => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.block_rounded,
      ),
      PosStatus.unknown => EnumPresentation.unknown(fallbackLabel: label),
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 3. حالة المستخدم (UserStatus)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveUserStatus(
    UserStatus status, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (status) {
      UserStatus.active => 'مفعّل',
      UserStatus.inactive => 'غير مفعّل',
      UserStatus.pending => 'قيد الانتظار',
      UserStatus.banned => 'محظور',
      UserStatus.unknown => 'حالة غير معروفة',
    });

    return switch (status) {
      UserStatus.active => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.check_circle_rounded,
      ),
      UserStatus.inactive => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.pause_circle_rounded,
      ),
      UserStatus.pending => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.hourglass_top_rounded,
      ),
      UserStatus.banned => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.block_rounded,
      ),
      UserStatus.unknown => EnumPresentation.unknown(fallbackLabel: label),
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 4. جهاز المستخدم (UserDeviceStatus)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveUserDeviceStatus(
    UserDeviceStatus status, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (status) {
      UserDeviceStatus.active => 'مفعّل',
      UserDeviceStatus.inactive => 'غير مفعّل',
      UserDeviceStatus.pending => 'قيد الانتظار',
      UserDeviceStatus.banned => 'محظور',
      UserDeviceStatus.unknown => 'حالة غير معروفة',
    });

    return switch (status) {
      UserDeviceStatus.active => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.check_circle_rounded,
      ),
      UserDeviceStatus.inactive => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.pause_circle_rounded,
      ),
      UserDeviceStatus.pending => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.hourglass_top_rounded,
      ),
      UserDeviceStatus.banned => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.block_rounded,
      ),
      UserDeviceStatus.unknown => EnumPresentation.unknown(
        fallbackLabel: label,
      ),
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 5. نوع الجهاز (DeviceType) — تصنيف حيادي دون ألوان تحذيرية
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveDeviceType(
    DeviceType type, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (type) {
      DeviceType.android => 'أندرويد',
      DeviceType.ios => 'آيفون',
      DeviceType.windows => 'ويندوز',
      DeviceType.linux => 'لينكس',
      DeviceType.mac => 'ماك',
      DeviceType.web => 'متصفح ويب',
      DeviceType.unknown => 'جهاز غير محدد',
    });

    return switch (type) {
      DeviceType.android => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.phone_android_rounded,
      ),
      DeviceType.ios => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.phone_iphone_rounded,
      ),
      DeviceType.windows => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.desktop_windows_rounded,
      ),
      DeviceType.linux => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.laptop_chromebook_rounded,
      ),
      DeviceType.mac => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.laptop_mac_rounded,
      ),
      DeviceType.web => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.language_rounded,
      ),
      DeviceType.unknown => EnumPresentation.unknown(fallbackLabel: label),
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 6. طلب التزويد (RequestStatus)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveRequestStatus(
    RequestStatus status, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (status) {
      RequestStatus.pending => 'قيد الانتظار',
      RequestStatus.approved => 'تمت الموافقة',
      RequestStatus.rejected => 'تم الرفض',
      RequestStatus.cancelled => 'ملغي',
      RequestStatus.unknown => 'حالة غير معروفة',
    });

    return switch (status) {
      RequestStatus.pending => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.hourglass_top_rounded,
      ),
      RequestStatus.approved => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.check_circle_rounded,
      ),
      RequestStatus.rejected => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.cancel_rounded,
      ),
      RequestStatus.cancelled => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.highlight_off_rounded,
      ),
      RequestStatus.unknown => EnumPresentation.unknown(fallbackLabel: label),
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 7. سداد الفاتورة (InvoicePaymentStatus)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveInvoicePaymentStatus(
    InvoicePaymentStatus status, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (status) {
      InvoicePaymentStatus.paid => 'مسدد بالكامل',
      InvoicePaymentStatus.partiallyPaid => 'سداد جزئي',
      InvoicePaymentStatus.unpaid => 'غير مسدد',
      InvoicePaymentStatus.unknown => 'حالة غير معروفة',
    });

    return switch (status) {
      InvoicePaymentStatus.paid => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.check_circle_rounded,
      ),
      InvoicePaymentStatus.partiallyPaid => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.pie_chart_rounded,
      ),
      InvoicePaymentStatus.unpaid => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.error_outline_rounded,
      ),
      InvoicePaymentStatus.unknown => EnumPresentation.unknown(
        fallbackLabel: label,
      ),
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 8. نوع المعاملة (SaleType)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveSaleType(
    SaleType type, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (type) {
      SaleType.cash => 'نقدي',
      SaleType.credit => 'آجل',
      SaleType.unknown => 'معاملة غير معروفة',
    });

    return switch (type) {
      SaleType.cash => EnumPresentation(
        label: label,
        tone: SemanticTone.info,
        icon: Icons.payments_outlined,
      ),
      SaleType.credit => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.credit_score_rounded,
      ),
      SaleType.unknown => EnumPresentation.unknown(fallbackLabel: label),
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 9. حركة المحفظة (WalletOperationType)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveWalletOperationType(
    WalletOperationType op, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (op) {
      WalletOperationType.deposit => 'إيداع',
      WalletOperationType.withdraw => 'سحب',
      WalletOperationType.unknown => 'عملية غير محددة',
    });

    return switch (op) {
      WalletOperationType.deposit => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.arrow_downward_rounded,
      ),
      WalletOperationType.withdraw => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.arrow_upward_rounded,
      ),
      WalletOperationType.unknown => EnumPresentation.unknown(
        fallbackLabel: label,
      ),
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 9.1. المركز المحاسبي للمحفظة (AccountingStatus)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveAccountingStatus(
    AccountingStatus status, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (status) {
      AccountingStatus.credit => 'دائن (له رصيد متاح)',
      AccountingStatus.debit => 'مدين (عليه مديونية للشبكة)',
      AccountingStatus.zero => 'متزن (لا يوجد رصيد أو مديونية)',
      AccountingStatus.unknown => 'حالة محاسبية غير محددة',
    });

    return switch (status) {
      AccountingStatus.credit => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.check_circle_rounded,
      ),
      AccountingStatus.debit => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.warning_amber_rounded,
      ),
      AccountingStatus.zero => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.horizontal_rule_rounded,
      ),
      AccountingStatus.unknown => EnumPresentation.unknown(
        fallbackLabel: label,
      ),
    };
  }

  /// Centralized presentation for receivable aging range identifiers.
  static EnumPresentation resolveReceivableAgingBucket(
    ReceivableAgingBucket bucket, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, bucket.label);
    return switch (bucket) {
      ReceivableAgingBucket.days0To30 => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.schedule_rounded,
      ),
      ReceivableAgingBucket.days31To60 => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.timelapse_rounded,
      ),
      ReceivableAgingBucket.days61To90 => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.warning_amber_rounded,
      ),
      ReceivableAgingBucket.over90 => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.error_outline_rounded,
      ),
      ReceivableAgingBucket.unknown => EnumPresentation.unknown(
        fallbackLabel: label,
      ),
    };
  }

  static EnumPresentation resolveBillingTrialEntitlementMode(
    BillingTrialEntitlementMode mode, {
    String? serverLabel,
    bool english = false,
  }) {
    final fallback = switch (mode) {
      BillingTrialEntitlementMode.fullPlan =>
        english ? 'Full plan' : 'كامل مزايا الخطة',
      BillingTrialEntitlementMode.restricted =>
        english ? 'Restricted features' : 'مزايا محددة',
      BillingTrialEntitlementMode.none =>
        english ? 'No operational features' : 'دون مزايا تشغيلية',
      BillingTrialEntitlementMode.unknown =>
        english ? 'Unknown entitlement mode' : 'نمط استحقاق غير معروف',
    };
    final label = _effectiveLabel(serverLabel, fallback);
    return switch (mode) {
      BillingTrialEntitlementMode.fullPlan => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.verified_rounded,
      ),
      BillingTrialEntitlementMode.restricted => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.tune_rounded,
      ),
      BillingTrialEntitlementMode.none => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.lock_outline_rounded,
      ),
      BillingTrialEntitlementMode.unknown => EnumPresentation.unknown(
        fallbackLabel: label,
      ),
    };
  }

  static EnumPresentation resolveBillingTrialDurationUnit(
    BillingTrialDurationUnit unit, {
    String? serverLabel,
    bool english = false,
  }) {
    final fallback = switch (unit) {
      BillingTrialDurationUnit.hour => english ? 'hour' : 'ساعة',
      BillingTrialDurationUnit.day => english ? 'day' : 'يوم',
      BillingTrialDurationUnit.week => english ? 'week' : 'أسبوع',
      BillingTrialDurationUnit.month => english ? 'month' : 'شهر',
      BillingTrialDurationUnit.unknown => english ? 'Unknown unit' : 'وحدة غير معروفة',
    };
    final label = _effectiveLabel(serverLabel, fallback);
    return unit == BillingTrialDurationUnit.unknown
        ? EnumPresentation.unknown(fallbackLabel: label)
        : EnumPresentation(label: label, tone: SemanticTone.neutral, icon: Icons.schedule_rounded);
  }

  static EnumPresentation resolveBillingTrialStartTrigger(
    BillingTrialStartTrigger trigger, {
    String? serverLabel,
    bool english = false,
  }) {
    final fallback = switch (trigger) {
      BillingTrialStartTrigger.purchase => english ? 'At purchase' : 'عند إتمام الشراء',
      BillingTrialStartTrigger.firstActivation => english ? 'At first activation' : 'عند أول تفعيل تشغيلي',
      BillingTrialStartTrigger.unknown => english ? 'Server-defined trigger' : 'حسب سياسة الخادم',
    };
    final label = _effectiveLabel(serverLabel, fallback);
    return trigger == BillingTrialStartTrigger.unknown
        ? EnumPresentation.unknown(fallbackLabel: label)
        : EnumPresentation(label: label, tone: SemanticTone.info, icon: Icons.play_circle_outline_rounded);
  }

  static EnumPresentation resolveBillingTrialRedemptionScope(
    BillingTrialRedemptionScope scope, {
    String? serverLabel,
    bool english = false,
  }) {
    final fallback = switch (scope) {
      BillingTrialRedemptionScope.network => english ? 'Once per network' : 'مرة واحدة للشبكة',
      BillingTrialRedemptionScope.billingAccount => english ? 'Once per billing account' : 'مرة واحدة لحساب الفوترة',
      BillingTrialRedemptionScope.product => english ? 'Once per product' : 'مرة واحدة لكل منتج',
      BillingTrialRedemptionScope.unknown => english ? 'Server-defined scope' : 'حسب سياسة الخادم',
    };
    final label = _effectiveLabel(serverLabel, fallback);
    return scope == BillingTrialRedemptionScope.unknown
        ? EnumPresentation.unknown(fallbackLabel: label)
        : EnumPresentation(label: label, tone: SemanticTone.neutral, icon: Icons.policy_outlined);
  }

  static EnumPresentation resolveBillingTrialEligibilityMode(
    BillingTrialEligibilityMode mode, {
    String? serverLabel,
    bool english = false,
  }) {
    final fallback = switch (mode) {
      BillingTrialEligibilityMode.all => english ? 'All eligible accounts' : 'جميع الحسابات المؤهلة',
      BillingTrialEligibilityMode.newNetwork => english ? 'New networks only' : 'الشبكات الجديدة فقط',
      BillingTrialEligibilityMode.newBillingAccount => english ? 'New billing accounts only' : 'حسابات الفوترة الجديدة فقط',
      BillingTrialEligibilityMode.unknown => english ? 'Server eligibility rules' : 'وفق تحقق الخادم',
    };
    final label = _effectiveLabel(serverLabel, fallback);
    return mode == BillingTrialEligibilityMode.unknown
        ? EnumPresentation.unknown(fallbackLabel: label)
        : EnumPresentation(label: label, tone: SemanticTone.info, icon: Icons.rule_outlined);
  }

  static EnumPresentation resolveBillingTrialEndBehavior(
    BillingTrialEndBehavior behavior, {
    String? serverLabel,
    bool english = false,
  }) {
    final fallback = switch (behavior) {
      BillingTrialEndBehavior.createInvoice => english ? 'Issue paid-cycle invoice' : 'إصدار فاتورة للدورة المدفوعة',
      BillingTrialEndBehavior.expire => english ? 'Expire without paid conversion' : 'إنهاء الاشتراك دون تحويل مدفوع',
      BillingTrialEndBehavior.unknown => english ? 'Server-defined end behavior' : 'حسب سياسة الخادم',
    };
    final label = _effectiveLabel(serverLabel, fallback);
    return behavior == BillingTrialEndBehavior.unknown
        ? EnumPresentation.unknown(fallbackLabel: label)
        : EnumPresentation(label: label, tone: SemanticTone.neutral, icon: Icons.event_available_outlined);
  }

  static EnumPresentation resolveBillingTrialAdjustmentType(
    BillingTrialAdjustmentType type, {
    String? serverLabel,
    bool english = false,
  }) {
    final fallback = switch (type) {
      BillingTrialAdjustmentType.extend => english ? 'Trial extended' : 'تمديد مدة التجربة',
      BillingTrialAdjustmentType.shorten => english ? 'Trial shortened' : 'تقليص مدة التجربة',
      BillingTrialAdjustmentType.terminate => english ? 'Trial terminated' : 'إنهاء التجربة',
      BillingTrialAdjustmentType.unknown => english ? 'Trial adjustment' : 'تعديل',
    };
    final label = _effectiveLabel(serverLabel, fallback);
    return type == BillingTrialAdjustmentType.unknown
        ? EnumPresentation.unknown(fallbackLabel: label)
        : EnumPresentation(label: label, tone: SemanticTone.info, icon: Icons.edit_calendar_outlined);
  }

  static String resolveBillingTrialEligibilityReason(String? code, {bool english = false}) =>
      switch (code) {
        'TRIAL_NOT_AVAILABLE' => english ? 'No published trial policy is available for this price' : 'لا توجد سياسة تجربة منشورة لهذا السعر',
        'TRIAL_ALREADY_REDEEMED' => english ? 'The trial has already been redeemed within this policy scope' : 'تم استخدام التجربة مسبقاً ضمن نطاق السياسة',
        null || '' => english ? 'Eligibility was determined by the server' : 'تم تحديد الأهلية بواسطة الخادم',
        _ => code.replaceAll('_', ' '),
      };

  static String resolveBillingPurchaseBlocker(String code, {bool english = false}) =>
      switch (code) {
        'DUNNING_POLICY_UNAVAILABLE' => english ? 'Collection policy is not published or active' : 'سياسة التحصيل غير منشورة أو غير فعالة',
        'NETWORK_SUBSCRIPTION_ALREADY_EXISTS' => english ? 'The network already has an active subscription lifecycle' : 'توجد دورة اشتراك قائمة للشبكة',
        _ => code.replaceAll('_', ' '),
      };

  static EnumPresentation resolveBillingFeatureType(
    BillingFeatureType type, {
    String? serverLabel,
    bool english = false,
  }) {
    final fallback = switch (type) {
      BillingFeatureType.boolean => english ? 'Toggle feature' : 'ميزة تفعيل أو تعطيل',
      BillingFeatureType.resourceLimit => english ? 'Resource limit' : 'حد موارد',
      BillingFeatureType.metered => english ? 'Metered usage' : 'استهلاك مقاس',
      BillingFeatureType.text => english ? 'Text value' : 'قيمة نصية',
      BillingFeatureType.json => english ? 'Structured settings' : 'إعدادات مركبة',
      BillingFeatureType.unknown => english ? 'Unknown feature type' : 'نوع ميزة غير معروف',
    };
    final label = _effectiveLabel(serverLabel, fallback);
    final tone = switch (type) {
      BillingFeatureType.boolean => SemanticTone.success,
      BillingFeatureType.resourceLimit => SemanticTone.primary,
      BillingFeatureType.metered => SemanticTone.info,
      BillingFeatureType.text || BillingFeatureType.json => SemanticTone.neutral,
      BillingFeatureType.unknown => SemanticTone.neutral,
    };
    final icon = switch (type) {
      BillingFeatureType.boolean => Icons.toggle_on_outlined,
      BillingFeatureType.resourceLimit => Icons.data_usage_outlined,
      BillingFeatureType.metered => Icons.speed_outlined,
      BillingFeatureType.text => Icons.text_fields_rounded,
      BillingFeatureType.json => Icons.data_object_rounded,
      BillingFeatureType.unknown => Icons.help_outline_rounded,
    };

    return type == BillingFeatureType.unknown
        ? EnumPresentation.unknown(fallbackLabel: label)
        : EnumPresentation(label: label, tone: tone, icon: icon);
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 10. النسخ الاحتياطي (BackupStatus)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveBackupStatus(
    BackupStatus status, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (status) {
      BackupStatus.queued => 'قيد الانتظار',
      BackupStatus.running => 'قيد التنفيذ',
      BackupStatus.success => 'تم بنجاح',
      BackupStatus.failed => 'فشل',
      BackupStatus.unknown => 'حالة غير معروفة',
    });

    return switch (status) {
      BackupStatus.queued => EnumPresentation(
        label: label,
        tone: SemanticTone.info,
        icon: Icons.schedule_rounded,
      ),
      BackupStatus.running => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.sync_rounded,
      ),
      BackupStatus.success => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.check_circle_rounded,
      ),
      BackupStatus.failed => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.error_outline_rounded,
      ),
      BackupStatus.unknown => EnumPresentation.unknown(fallbackLabel: label),
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 12. مفتاح الدور (RoleKey)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveRoleKey(
    RoleKey roleKey, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (roleKey) {
      RoleKey.superAdmin => 'مدير النظام',
      RoleKey.networkOwner => 'مالك الشبكة',
      RoleKey.networkUser => 'مستخدم الشبكة',
      RoleKey.posAgent => 'وكيل نقطة البيع',
      RoleKey.posUser => 'مستخدم نقطة البيع',
      RoleKey.supportAgent => 'وكيل الدعم الفني',
      RoleKey.accountant => 'محاسب عام',
      RoleKey.networkAccountant => 'محاسب الشبكة',
      RoleKey.posAccountant => 'محاسب نقطة البيع',
      RoleKey.unknown => 'دور غير محدد',
    });

    return EnumPresentation(
      label: label,
      tone: SemanticTone.neutral,
      icon: Icons.badge_outlined,
      isKnown: roleKey.isKnown,
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 13. نطاق الدور (RoleScope)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveRoleScope(
    RoleScope scope, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (scope) {
      RoleScope.platform => 'المنصة العامة',
      RoleScope.network => 'مزود الشبكة',
      RoleScope.pos => 'نقطة البيع',
      RoleScope.unknown => 'نطاق غير محدد',
    });

    return EnumPresentation(
      label: label,
      tone: SemanticTone.neutral,
      icon: Icons.domain_outlined,
      isKnown: scope.isKnown,
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 14. رابط الشراكة المنطقي (Network–POS Boolean Link Status)
  // تمثيل لحقل Boolean صريح دون ابتداع Enum وهمي
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveLinkStatus(
    bool isActive, {
    String? customLabel,
  }) {
    return EnumPresentation(
      label: customLabel ?? (isActive ? 'نشط' : 'معطل'),
      tone: isActive ? SemanticTone.success : SemanticTone.neutral,
      icon: isActive ? Icons.link_rounded : Icons.link_off_rounded,
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 15. حالة دعوة ربط نقطة البيع (LinkingChallengeStatus)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveLinkingChallengeStatus(
    LinkingChallengeStatus status, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (status) {
      LinkingChallengeStatus.pending => 'قيد الانتظار',
      LinkingChallengeStatus.consumed => 'مكتمل',
      LinkingChallengeStatus.expired => 'منتهي الصلاحية',
      LinkingChallengeStatus.revoked => 'ملغي',
      LinkingChallengeStatus.unknown => 'حالة غير معروفة',
    });

    return switch (status) {
      LinkingChallengeStatus.pending => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.hourglass_top_rounded,
      ),
      LinkingChallengeStatus.consumed => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.check_circle_rounded,
      ),
      LinkingChallengeStatus.expired => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.timer_off_outlined,
      ),
      LinkingChallengeStatus.revoked => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.cancel_outlined,
      ),
      LinkingChallengeStatus.unknown => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.help_outline_rounded,
        isKnown: false,
      ),
    };
  }

  static EnumPresentation resolveMembershipStatus(
    MembershipStatus status, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (status) {
      MembershipStatus.active => 'نشط',
      MembershipStatus.suspended => 'موقوف',
      MembershipStatus.invited => 'بانتظار التفعيل',
      MembershipStatus.unknown => 'حالة غير معروفة',
    });

    return switch (status) {
      MembershipStatus.active => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.check_circle_rounded,
      ),
      MembershipStatus.suspended => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.pause_circle_outline_rounded,
      ),
      MembershipStatus.invited => EnumPresentation(
        label: label,
        tone: SemanticTone.info,
        icon: Icons.hourglass_top_rounded,
      ),
      MembershipStatus.unknown => EnumPresentation.unknown(
        fallbackLabel: label,
      ),
    };
  }

  /// Resolves lifecycle event labels and semantic tones in the central registry.
  static EnumPresentation resolveBillingSubscriptionEventType(
    BillingSubscriptionEventType eventType, {
    String? serverLabel,
    String? rawValue,
    bool english = false,
  }) {
    final fallback = switch (eventType) {
      BillingSubscriptionEventType.trialStarted => english ? 'Trial started' : 'بدأت الفترة التجريبية',
      BillingSubscriptionEventType.subscriptionCreated => english ? 'Subscription created' : 'تم إنشاء الاشتراك',
      BillingSubscriptionEventType.trialPendingApproval => english ? 'Trial pending approval' : 'التجربة بانتظار الموافقة',
      BillingSubscriptionEventType.trialReserved => english ? 'Trial reserved' : 'تم حجز أهلية التجربة',
      BillingSubscriptionEventType.zeroValueSubscriptionActivated => english ? 'Free subscription activated' : 'تم تفعيل الاشتراك المجاني',
      BillingSubscriptionEventType.initialInvoiceIssued => english ? 'Initial invoice issued' : 'صدرت الفاتورة الأولى',
      BillingSubscriptionEventType.cancellationScheduled => english ? 'Cancellation scheduled' : 'تمت جدولة إلغاء الاشتراك',
      BillingSubscriptionEventType.subscriptionCanceled => english ? 'Subscription canceled' : 'تم إلغاء الاشتراك',
      BillingSubscriptionEventType.trialStartedOnFirstActivation => english ? 'Trial started on first activation' : 'بدأت التجربة عند أول تفعيل',
      BillingSubscriptionEventType.subscriptionCanceledAtPeriodEnd => english ? 'Subscription ended at period end' : 'انتهى الاشتراك عند نهاية الفترة',
      BillingSubscriptionEventType.trialExpiredWithoutConversion => english ? 'Trial expired without conversion' : 'انتهت التجربة دون التحويل إلى اشتراك',
      BillingSubscriptionEventType.trialConvertedToFreePlan => english ? 'Trial converted to free plan' : 'تحولت التجربة إلى الخطة المجانية',
      BillingSubscriptionEventType.zeroValueRenewalSettled => english ? 'Free renewal settled' : 'اكتمل التجديد المجاني',
      BillingSubscriptionEventType.trialConversionInvoiceIssued => english ? 'Trial conversion invoice issued' : 'صدرت فاتورة التحويل من التجربة',
      BillingSubscriptionEventType.renewalInvoiceIssued => english ? 'Renewal invoice issued' : 'صدرت فاتورة التجديد',
      BillingSubscriptionEventType.paymentRecovered => english ? 'Payment recovered' : 'استُعيد الاشتراك بعد السداد',
      BillingSubscriptionEventType.paymentSucceeded => english ? 'Payment verified' : 'تم اعتماد سداد الاشتراك',
      BillingSubscriptionEventType.unknown => rawValue?.trim().isNotEmpty == true
          ? rawValue!.trim().replaceAll('_', ' ')
          : (english ? 'Subscription lifecycle event' : 'حدث في دورة الاشتراك'),
    };
    final label = _effectiveLabel(serverLabel, fallback);

    if (eventType == BillingSubscriptionEventType.unknown) {
      return EnumPresentation.unknown(fallbackLabel: label);
    }

    final tone = switch (eventType) {
      BillingSubscriptionEventType.trialStarted ||
      BillingSubscriptionEventType.subscriptionCreated ||
      BillingSubscriptionEventType.zeroValueSubscriptionActivated ||
      BillingSubscriptionEventType.trialStartedOnFirstActivation ||
      BillingSubscriptionEventType.trialConvertedToFreePlan ||
      BillingSubscriptionEventType.zeroValueRenewalSettled ||
      BillingSubscriptionEventType.paymentRecovered ||
      BillingSubscriptionEventType.paymentSucceeded => SemanticTone.success,
      BillingSubscriptionEventType.trialPendingApproval ||
      BillingSubscriptionEventType.trialReserved ||
      BillingSubscriptionEventType.cancellationScheduled => SemanticTone.warning,
      BillingSubscriptionEventType.initialInvoiceIssued ||
      BillingSubscriptionEventType.trialConversionInvoiceIssued ||
      BillingSubscriptionEventType.renewalInvoiceIssued => SemanticTone.info,
      BillingSubscriptionEventType.subscriptionCanceled ||
      BillingSubscriptionEventType.subscriptionCanceledAtPeriodEnd ||
      BillingSubscriptionEventType.trialExpiredWithoutConversion => SemanticTone.neutral,
      BillingSubscriptionEventType.unknown => SemanticTone.neutral,
    };
    final icon = switch (tone) {
      SemanticTone.success => Icons.check_circle_outline_rounded,
      SemanticTone.warning => Icons.schedule_rounded,
      SemanticTone.info => Icons.receipt_long_rounded,
      SemanticTone.danger => Icons.error_outline_rounded,
      SemanticTone.primary => Icons.circle_outlined,
      SemanticTone.neutral => Icons.history_rounded,
    };

    return EnumPresentation(label: label, tone: tone, icon: icon);
  }

  // ──────────────────────────────────────────────────────────────────────────
  // حالات الاشتراكات والتجارب والفواتير والمدفوعات (BillingStatus)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveBillingStatus(
    BillingStatus status, {
    String? serverLabel,
    bool english = false,
  }) {
    const arabicLabels = <BillingStatus, String>{
      BillingStatus.incomplete: 'غير مكتمل',
      BillingStatus.trialing: 'تجريبي',
      BillingStatus.active: 'نشط',
      BillingStatus.pastDue: 'متأخر السداد',
      BillingStatus.paused: 'متوقف مؤقتاً',
      BillingStatus.suspended: 'معلق',
      BillingStatus.canceled: 'ملغي',
      BillingStatus.ended: 'منتهي',
      BillingStatus.reserved: 'محجوز',
      BillingStatus.pendingApproval: 'بانتظار الموافقة',
      BillingStatus.completed: 'مكتمل',
      BillingStatus.expired: 'منتهي',
      BillingStatus.rejected: 'مرفوض',
      BillingStatus.revoked: 'مسحوب',
      BillingStatus.draft: 'مسودة',
      BillingStatus.issued: 'صادر',
      BillingStatus.open: 'مفتوح',
      BillingStatus.partiallyPaid: 'مدفوع جزئياً',
      BillingStatus.partiallyCredited: 'عليه إشعار دائن جزئي',
      BillingStatus.paid: 'مدفوع',
      BillingStatus.credited: 'مغطى بإشعار دائن',
      BillingStatus.uncollectible: 'متعذر التحصيل',
      BillingStatus.voided: 'ملغى',
      BillingStatus.pendingReview: 'بانتظار المراجعة',
      BillingStatus.verified: 'معتمد',
      BillingStatus.failed: 'فاشل',
      BillingStatus.refunded: 'مسترد',
      BillingStatus.partiallyRefunded: 'مسترد جزئياً',
      BillingStatus.pending: 'قيد الانتظار',
      BillingStatus.queued: 'في قائمة الانتظار',
      BillingStatus.cancelled: 'ملغي',
      BillingStatus.unknown: 'حالة غير معروفة',
    };
    const englishLabels = <BillingStatus, String>{
      BillingStatus.incomplete: 'Incomplete',
      BillingStatus.trialing: 'Trial',
      BillingStatus.active: 'Active',
      BillingStatus.pastDue: 'Past due',
      BillingStatus.paused: 'Paused',
      BillingStatus.suspended: 'Suspended',
      BillingStatus.canceled: 'Canceled',
      BillingStatus.ended: 'Ended',
      BillingStatus.reserved: 'Reserved',
      BillingStatus.pendingApproval: 'Pending approval',
      BillingStatus.completed: 'Completed',
      BillingStatus.expired: 'Expired',
      BillingStatus.rejected: 'Rejected',
      BillingStatus.revoked: 'Revoked',
      BillingStatus.draft: 'Draft',
      BillingStatus.issued: 'Issued',
      BillingStatus.open: 'Open',
      BillingStatus.partiallyPaid: 'Partially paid',
      BillingStatus.partiallyCredited: 'Partially credited',
      BillingStatus.paid: 'Paid',
      BillingStatus.credited: 'Credited',
      BillingStatus.uncollectible: 'Uncollectible',
      BillingStatus.voided: 'Void',
      BillingStatus.pendingReview: 'Pending review',
      BillingStatus.verified: 'Verified',
      BillingStatus.failed: 'Failed',
      BillingStatus.refunded: 'Refunded',
      BillingStatus.partiallyRefunded: 'Partially refunded',
      BillingStatus.pending: 'Pending',
      BillingStatus.queued: 'Queued',
      BillingStatus.cancelled: 'Canceled',
      BillingStatus.unknown: 'Unknown status',
    };
    final label = _effectiveLabel(
      serverLabel,
      (english ? englishLabels : arabicLabels)[status] ?? status.wireValue,
    );
    if (!status.isKnown) {
      return EnumPresentation.unknown(fallbackLabel: label);
    }

    final tone = switch (status) {
      BillingStatus.active ||
      BillingStatus.completed ||
      BillingStatus.paid ||
      BillingStatus.issued ||
      BillingStatus.credited ||
      BillingStatus.verified => SemanticTone.success,
      BillingStatus.pastDue ||
      BillingStatus.paused ||
      BillingStatus.suspended ||
      BillingStatus.pendingApproval ||
      BillingStatus.partiallyPaid ||
      BillingStatus.partiallyCredited ||
      BillingStatus.open ||
      BillingStatus.pendingReview ||
      BillingStatus.partiallyRefunded => SemanticTone.warning,
      BillingStatus.rejected ||
      BillingStatus.uncollectible ||
      BillingStatus.failed => SemanticTone.danger,
      BillingStatus.trialing ||
      BillingStatus.reserved ||
      BillingStatus.pending ||
      BillingStatus.queued ||
      BillingStatus.refunded => SemanticTone.info,
      _ => SemanticTone.neutral,
    };
    final icon = switch (tone) {
      SemanticTone.success => Icons.check_circle_rounded,
      SemanticTone.warning => Icons.schedule_rounded,
      SemanticTone.danger => Icons.error_outline_rounded,
      SemanticTone.info => Icons.info_outline_rounded,
      SemanticTone.primary => Icons.circle_outlined,
      SemanticTone.neutral => Icons.circle_outlined,
    };

    return EnumPresentation(
      label: label,
      tone: tone,
      icon: icon,
      isKnown: true,
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 20. حالة تفعيل باقة كروت الإنترنت (PackageStatus)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolvePackageStatus(
    PackageStatus status, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (status) {
      PackageStatus.active => 'نشطة ومفعلة',
      PackageStatus.inactive => 'معطلة',
      PackageStatus.unknown => 'حالة غير معروفة',
    });

    return switch (status) {
      PackageStatus.active => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.check_circle_rounded,
        isKnown: true,
      ),
      PackageStatus.inactive => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.pause_circle_outline_rounded,
        isKnown: true,
      ),
      PackageStatus.unknown => EnumPresentation.unknown(fallbackLabel: label),
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // 21. أنواع الإشعارات والتنبيهات الموجهة (NotificationType)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolveNotificationType(
    NotificationType type, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (type) {
      NotificationType.saleInvoiceCreated => 'فاتورة مبيعات جديدة',
      NotificationType.saleInvoiceCompleted => 'اكتمال فاتورة المبيعات',
      NotificationType.saleInvoiceCancelled => 'إلغاء فاتورة مبيعات',
      NotificationType.voucherRequestCreated => 'طلب كروت إنترنت جديد',
      NotificationType.voucherRequestApproved => 'تمت الموافقة على طلب الكروت',
      NotificationType.voucherRequestRejected => 'تم رفض طلب الكروت',
      NotificationType.voucherRequestCancelled => 'تم إلغاء طلب الكروت',
      NotificationType.walletDeposit => 'إيداع في المحفظة',
      NotificationType.walletWithdrawal => 'سحب من المحفظة',
      NotificationType.walletTransfer => 'تحويل رصيد محفظة',
      NotificationType.supportTicketCreated => 'تذكرة دعم فني جديدة',
      NotificationType.supportTicketReplied => 'رد جديد على تذكرة الدعم',
      NotificationType.supportTicketClosed => 'إغلاق تذكرة الدعم',
      NotificationType.networkApproved => 'اعتماد مزود الشبكة',
      NotificationType.networkRejected => 'رفض مزود الشبكة',
      NotificationType.posApproved => 'اعتماد نقطة البيع',
      NotificationType.posRejected => 'رفض نقطة البيع',
      NotificationType.securityLoginAlert => 'تنبيه تسجيل دخول',
      NotificationType.securityDeviceBlocked => 'حظر أو تعطيل جهاز',
      NotificationType.securityPasswordChanged => 'تغيير كلمة المرور',
      NotificationType.systemAnnouncement => 'إعلان إداري عام',
      NotificationType.generalInfo => 'إشعار توجيهي عام',
      NotificationType.billingInvoicePaymentReminder => 'تذكير بسداد فاتورة الفوترة',
      NotificationType.billingSubscriptionRenewalReminder => 'تذكير بتجديد الاشتراك',
      NotificationType.billingInvoiceIssued => 'إصدار فاتورة فوترة جديدة',
      NotificationType.billingPaymentVerified => 'اعتماد دفعة فوترة',
      NotificationType.billingPaymentRejected => 'رفض طلب دفع',
      NotificationType.billingSubscriptionActivated => 'تفعيل الاشتراك',
      NotificationType.billingSubscriptionCanceled => 'إلغاء الاشتراك',
      NotificationType.billingSubscriptionCancellationScheduled => 'جدولة إلغاء الاشتراك',
      NotificationType.billingCreditNoteIssued => 'إصدار إشعار دائن',
      NotificationType.billingRefundCompleted => 'اكتمال استرداد مالي',
      NotificationType.unknown => 'تنبيه نظام',
    });

    return switch (type) {
      NotificationType.saleInvoiceCreated => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.receipt_long_rounded,
        isKnown: true,
      ),
      NotificationType.saleInvoiceCompleted => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.check_circle_rounded,
        isKnown: true,
      ),
      NotificationType.saleInvoiceCancelled => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.cancel_rounded,
        isKnown: true,
      ),
      NotificationType.voucherRequestCreated => EnumPresentation(
        label: label,
        tone: SemanticTone.primary,
        icon: Icons.inventory_2_rounded,
        isKnown: true,
      ),
      NotificationType.voucherRequestApproved => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.task_alt_rounded,
        isKnown: true,
      ),
      NotificationType.voucherRequestRejected => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.highlight_off_rounded,
        isKnown: true,
      ),
      NotificationType.voucherRequestCancelled => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.remove_shopping_cart_rounded,
        isKnown: true,
      ),
      NotificationType.walletDeposit => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.account_balance_wallet_rounded,
        isKnown: true,
      ),
      NotificationType.walletWithdrawal => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.payments_rounded,
        isKnown: true,
      ),
      NotificationType.walletTransfer => EnumPresentation(
        label: label,
        tone: SemanticTone.primary,
        icon: Icons.currency_exchange_rounded,
        isKnown: true,
      ),
      NotificationType.supportTicketCreated => EnumPresentation(
        label: label,
        tone: SemanticTone.info,
        icon: Icons.support_agent_rounded,
        isKnown: true,
      ),
      NotificationType.supportTicketReplied => EnumPresentation(
        label: label,
        tone: SemanticTone.info,
        icon: Icons.forum_rounded,
        isKnown: true,
      ),
      NotificationType.supportTicketClosed => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.mark_chat_read_rounded,
        isKnown: true,
      ),
      NotificationType.networkApproved => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.hub_rounded,
        isKnown: true,
      ),
      NotificationType.networkRejected => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.lan_rounded,
        isKnown: true,
      ),
      NotificationType.posApproved => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.storefront_rounded,
        isKnown: true,
      ),
      NotificationType.posRejected => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.domain_disabled_rounded,
        isKnown: true,
      ),
      NotificationType.securityLoginAlert => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.devices_rounded,
        isKnown: true,
      ),
      NotificationType.securityDeviceBlocked => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.gpp_bad_rounded,
        isKnown: true,
      ),
      NotificationType.securityPasswordChanged => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.lock_reset_rounded,
        isKnown: true,
      ),
      NotificationType.systemAnnouncement => EnumPresentation(
        label: label,
        tone: SemanticTone.info,
        icon: Icons.campaign_rounded,
        isKnown: true,
      ),
      NotificationType.generalInfo => EnumPresentation(
        label: label,
        tone: SemanticTone.primary,
        icon: Icons.info_outline_rounded,
        isKnown: true,
      ),
      NotificationType.billingInvoicePaymentReminder => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.receipt_long_rounded,
        isKnown: true,
      ),
      NotificationType.billingSubscriptionRenewalReminder => EnumPresentation(
        label: label,
        tone: SemanticTone.info,
        icon: Icons.autorenew_rounded,
        isKnown: true,
      ),
      NotificationType.billingInvoiceIssued => EnumPresentation(
        label: label,
        tone: SemanticTone.info,
        icon: Icons.request_quote_rounded,
        isKnown: true,
      ),
      NotificationType.billingPaymentVerified => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.verified_rounded,
        isKnown: true,
      ),
      NotificationType.billingPaymentRejected => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.payment_rounded,
        isKnown: true,
      ),
      NotificationType.billingSubscriptionActivated => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.check_circle_rounded,
        isKnown: true,
      ),
      NotificationType.billingSubscriptionCanceled => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.event_busy_rounded,
        isKnown: true,
      ),
      NotificationType.billingSubscriptionCancellationScheduled => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.schedule_rounded,
        isKnown: true,
      ),
      NotificationType.billingCreditNoteIssued => EnumPresentation(
        label: label,
        tone: SemanticTone.info,
        icon: Icons.note_alt_rounded,
        isKnown: true,
      ),
      NotificationType.billingRefundCompleted => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.currency_exchange_rounded,
        isKnown: true,
      ),
      NotificationType.unknown => EnumPresentation.unknown(fallbackLabel: label),
    };
  }

  // ──────────────────────────────────────────────────────────────────────────
  // ──────────────────────────────────────────────────────────────────────────
  // اتفاقيات خصم الباقات (Package POS Discount)
  // ──────────────────────────────────────────────────────────────────────────
  static EnumPresentation resolvePackageDiscountValidityState(
    PackageDiscountValidityState state, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (state) {
      PackageDiscountValidityState.effective => 'سارية الآن',
      PackageDiscountValidityState.scheduled => 'مجدولة',
      PackageDiscountValidityState.expired => 'منتهية',
      PackageDiscountValidityState.disabled => 'معطّلة',
      PackageDiscountValidityState.unknown => 'حالة غير معروفة',
    });

    return switch (state) {
      PackageDiscountValidityState.effective => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.check_circle_rounded,
      ),
      PackageDiscountValidityState.scheduled => EnumPresentation(
        label: label,
        tone: SemanticTone.warning,
        icon: Icons.schedule_rounded,
      ),
      PackageDiscountValidityState.expired => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.history_rounded,
      ),
      PackageDiscountValidityState.disabled => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.pause_circle_outline_rounded,
      ),
      PackageDiscountValidityState.unknown =>
        EnumPresentation.unknown(fallbackLabel: label),
    };
  }

  static EnumPresentation resolvePackageDiscountActivationStatus(
    PackageDiscountActivationStatus status, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (status) {
      PackageDiscountActivationStatus.enabled => 'مفعّلة',
      PackageDiscountActivationStatus.disabled => 'غير مفعّلة',
      PackageDiscountActivationStatus.unknown => 'حالة تفعيل غير معروفة',
    });

    return switch (status) {
      PackageDiscountActivationStatus.enabled => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.toggle_on_rounded,
      ),
      PackageDiscountActivationStatus.disabled => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.toggle_off_outlined,
      ),
      PackageDiscountActivationStatus.unknown =>
        EnumPresentation.unknown(fallbackLabel: label),
    };
  }

  static EnumPresentation resolveUserSessionStatus(
    UserSessionStatus status, {
    String? serverLabel,
  }) {
    final label = _effectiveLabel(serverLabel, switch (status) {
      UserSessionStatus.active => 'نشطة',
      UserSessionStatus.expired => 'منتهية',
      UserSessionStatus.revoked => 'ملغاة',
      UserSessionStatus.unknown => 'غير معروفة',
    });

    return switch (status) {
      UserSessionStatus.active => EnumPresentation(
        label: label,
        tone: SemanticTone.success,
        icon: Icons.sensors_rounded,
      ),
      UserSessionStatus.expired => EnumPresentation(
        label: label,
        tone: SemanticTone.neutral,
        icon: Icons.schedule_rounded,
      ),
      UserSessionStatus.revoked => EnumPresentation(
        label: label,
        tone: SemanticTone.danger,
        icon: Icons.sensors_off_rounded,
      ),
      UserSessionStatus.unknown =>
        EnumPresentation.unknown(fallbackLabel: label),
    };
  }

  static EnumPresentation resolveNotificationFilter(
    NotificationFilter filter,
  ) {
    return switch (filter) {
      NotificationFilter.all => const EnumPresentation(
        label: 'الكل',
        tone: SemanticTone.primary,
        icon: Icons.all_inbox_rounded,
      ),
      NotificationFilter.unread => const EnumPresentation(
        label: 'غير المقروءة',
        tone: SemanticTone.info,
        icon: Icons.mark_email_unread_rounded,
      ),
      NotificationFilter.read => const EnumPresentation(
        label: 'المقروءة',
        tone: SemanticTone.neutral,
        icon: Icons.mark_email_read_rounded,
      ),
      NotificationFilter.financial => const EnumPresentation(
        label: 'مالية',
        tone: SemanticTone.success,
        icon: Icons.account_balance_wallet_rounded,
      ),
      NotificationFilter.operational => const EnumPresentation(
        label: 'عمليات',
        tone: SemanticTone.primary,
        icon: Icons.sync_alt_rounded,
      ),
      NotificationFilter.security => const EnumPresentation(
        label: 'أمان',
        tone: SemanticTone.warning,
        icon: Icons.security_rounded,
      ),
      NotificationFilter.support => const EnumPresentation(
        label: 'دعم فني',
        tone: SemanticTone.info,
        icon: Icons.support_agent_rounded,
      ),
    };
  }

  // المساعدات الداخلية
  // ──────────────────────────────────────────────────────────────────────────
  static String _effectiveLabel(String? serverLabel, String fallback) {
    if (serverLabel != null && serverLabel.trim().isNotEmpty) {
      return serverLabel.trim();
    }
    return fallback;
  }
}
