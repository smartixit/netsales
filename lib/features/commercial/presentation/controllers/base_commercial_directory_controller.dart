import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/features/commercial/domain/entities/network_pos_link_entity.dart';
import 'package:netsales/widgets/cards/custom_kpi_card_data.dart';
import 'package:netsales/widgets/inputs/custom_dropdown.dart';
import 'package:netsales/widgets/inputs/custom_search_filter_option.dart';

/// العقد المعماري الموحد لمتحكمات استعراض وإدارة دليل الشركاء التجاريين (BaseCommercialDirectoryController)
///
/// يمثل نمط الاستراتيجية المؤسسي (Strategy Pattern) لإدارة شاشات الشركاء المشتركة بين مساحات العمل:
/// - يفصل الواجهة التصريحية تماماً عن المنطق التشغيلي الخاص بكل مساحة عمل.
/// - يضمن أن تكون الشاشة [CommercialDirectoryScreen] كوداً تصريحياً بحتاً (100% Declarative UI) بدون أي تفرعات شرطية.
abstract class BaseCommercialDirectoryController extends GetxController {
  /// عنوان الصفحة القيادي
  String get pageTitle;

  /// الوصف التوضيحي في ترويسة الصفحة
  String get pageSubtitle;

  /// أيقونة الترويسة الرئيسية
  IconData get pageIcon;

  /// الزر التفاعلي في ترويسة الصفحة (مثل زر دعوة نقطة بيع أو ربط مزود)
  bool get hasHeaderAction;
  void onHeaderAction();
  bool get canTogglePartnerLink;
  bool get canDeletePartnerLink;
  bool get canViewPartnerWallet;
  bool get canViewRelationshipLifecycle;
  Future<void> togglePartnerLink(NetworkPosLinkEntity link);
  Future<void> deletePartnerLink(NetworkPosLinkEntity link);
  void openPosWalletStatement(NetworkPosLinkEntity link);
  void openRelationshipLifecycle(NetworkPosLinkEntity link);
  RxnInt get selectedScopeId;
  String get scopeFilterLabel;
  List<CustomSearchFilterOption<int?>> get scopeFilterOptions;
  void onScopeFilterChanged(int? id);
  int get totalPartnersCount;
  int get activePartnersCount;
  int get inactivePartnersCount;


  List<CustomKpiCardData> buildKpiCards(BuildContext context) {
    final colors = context.colors;
    final active = EnumPresentationRegistry.resolveLinkStatus(true);
    final inactive = EnumPresentationRegistry.resolveLinkStatus(false);

    return [
      CustomKpiCardData(
        label: 'الكل',
        count: totalPartnersCount,
        icon: Icons.all_inbox_rounded,
        accentColor: colors.primary,
        statusKey: null,
      ),
      CustomKpiCardData(
        label: active.label,
        count: activePartnersCount,
        icon: active.icon ?? Icons.check_circle_rounded,
        accentColor: active.tone.color(context),
        statusKey: '1',
      ),
      CustomKpiCardData(
        label: inactive.label,
        count: inactivePartnersCount,
        icon: inactive.icon ?? Icons.pause_circle_rounded,
        accentColor: inactive.tone.color(context),
        statusKey: '0',
      ),
    ];
  }

  Widget? buildExtraFilters(BuildContext context) {
    final options = scopeFilterOptions;
    if (options.isEmpty) return null;

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: CustomDropdown<int?>(
        label: scopeFilterLabel,
        searchEnabled: false,
        rxValue: selectedScopeId,
        items: options.map((option) => DropdownItem<int?>(
          value: option.value,
          child: Text(option.label),
        )).toList(growable: false),
        onChanged: onScopeFilterChanged,
      ),
    );
  }


  /// تلميح حقل البحث النصي
  List<CustomSearchFilterOption<String?>> get filterOptions {
    final active = EnumPresentationRegistry.resolveLinkStatus(true);
    final inactive = EnumPresentationRegistry.resolveLinkStatus(false);
    return [
      const CustomSearchFilterOption<String?>(
        label: 'الكل',
        value: null,
        icon: Icons.all_inbox_rounded,
      ),
      CustomSearchFilterOption<String?>(
        label: active.label,
        value: '1',
        icon: active.icon ?? Icons.check_circle_rounded,
      ),
      CustomSearchFilterOption<String?>(
        label: inactive.label,
        value: '0',
        icon: inactive.icon ?? Icons.pause_circle_rounded,
      ),
    ];
  }

  String get searchHint;

  /// هل العرض من منظور مساحة الشبكة
  bool get isNetworkView;

  /// قائمة روابط الشركاء التفاعلية
  RxList<NetworkPosLinkEntity> get links;

  /// حالة التحميل الأولي
  RxBool get isLoading;

  /// رسالة الخطأ الأولي إن وجدت
  RxnString get errorMessage;

  /// هل تتوفر صفحات إضافية للترقيم
  bool get hasMore;

  /// حالة تحميل الصفحة الإضافية
  RxBool get isLoadingMore;

  /// خطأ تحميل الصفحة الإضافية إن وجد
  RxnString get loadMoreError;

  /// فلتر الحالة المعتمد النشط (null = الكل)
  RxnString get statusFilter;

  /// النص المستعلم عنه حالياً
  RxString get searchQuery;

  /// وحدة التحكم النصية بحقل البحث
  TextEditingController get searchController;

  /// إعادة تحديث البيانات والقائمة من البداية
  Future<void> refreshDirectory();

  /// تحميل المزيد من السجلات (Cursor Pagination)
  Future<void> loadMoreLinks();

  /// تعيين فلتر الحالة
  void setStatusFilter(String? status);

  /// مسح كافة الفلاتر والبحث
  void resetFilters();
}
