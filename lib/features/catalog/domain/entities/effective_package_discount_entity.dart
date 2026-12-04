/// كيان الخصم الفعلي المطبق لنقطة بيع على باقة معينة (Effective Package Discount Entity)
/// يعكس القيم المالية المعتمدة سيادياً من خادم Laravel (Server-Authoritative Values §34)
class EffectivePackageDiscountEntity {
  /// Identifies the package when the entity is returned by the POS discount catalogue.
  final int? packageId;

  /// Indicates whether the custom discount is active at the current server time.
  final bool isEffectiveNow;

  /// Discount rate in percent (for example, 15 means 15%).
  final double discountCash;

  /// Credit-sale discount rate in percent (for example, 8 means 8%).
  final double discountCredit;

  /// هل هذا الخصم مخصص واستثنائي لنقطة البيع (true) أم هو الخصم العام الافتراضي للباقة (false)؟
  final bool isCustom;

  /// السعر الأساسي للكرت قبل الخصم
  final double originalPackagePrice;

  /// السعر الفعلي النقدي المعتمد بعد الخصم
  final double effectiveCashPrice;

  /// السعر الفعلي الآجل المعتمد بعد الخصم
  final double effectiveCreditPrice;

  /// Server-calculated cash discount amount per voucher, in currency units.
  final double cashSavings;

  /// Server-calculated credit discount amount per voucher, in currency units.
  final double creditSavings;

  const EffectivePackageDiscountEntity({
    this.packageId,
    this.isEffectiveNow = true,
    required this.discountCash,
    required this.discountCredit,
    required this.isCustom,
    required this.originalPackagePrice,
    required this.effectiveCashPrice,
    required this.effectiveCreditPrice,
    required this.cashSavings,
    required this.creditSavings,
  });
}
