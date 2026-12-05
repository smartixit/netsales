import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/enums/wallet_operation_type.dart';
import 'package:netsales/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/wallet/presentation/controllers/wallet_filter_controller.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/inputs/custom_search_filter_bar.dart';
import 'package:netsales/widgets/pickers/custom_date_picker_modal.dart';

/// البحث والتصفية الخادمية لسجلات دفاتر المحافظ.
class PosWalletFilterRibbon extends StatelessWidget {
  const PosWalletFilterRibbon({
    super.key,
    required this.controller,
    this.resultsCount,
  });

  final WalletFilterController controller;
  final int? resultsCount;

  @override
  Widget build(BuildContext context) {
    final depositPresentation =
        EnumPresentationRegistry.resolveWalletOperationType(
      WalletOperationType.deposit,
    );
    final withdrawPresentation =
        EnumPresentationRegistry.resolveWalletOperationType(
      WalletOperationType.withdraw,
    );

    return Obx(() {
      final from = controller.fromDate.value;
      final to = controller.toDate.value;
      final hasDateFilter = from != null || to != null;
      final hasActiveFilters =
          controller.searchQuery.value.trim().isNotEmpty ||
          controller.selectedOperationType.value != null ||
          hasDateFilter;
      final dateLabel = hasDateFilter
          ? (from ?? 'البداية') + '  —  ' + (to ?? 'حتى الآن')
          : 'الفترة الزمنية';

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomSearchFilterBar<WalletOperationType?>(
            searchController: controller.searchController,
            searchQuery: controller.searchQuery.value,
            searchHint: 'ابحث في البيان أو رقم الحركة أو المنفذ...',
            onSearchChanged: controller.onSearchChanged,
            onClearSearch: controller.clearSearch,
            selectedFilter: controller.selectedOperationType.value,
            onFilterChanged: controller.setOperationFilter,
            filterOptions: [
              const CustomSearchFilterOption<WalletOperationType?>(
                label: 'كل الحركات',
                value: null,
              ),
              CustomSearchFilterOption<WalletOperationType?>(
                label: depositPresentation.label,
                icon: depositPresentation.icon,
                value: WalletOperationType.deposit,
              ),
              CustomSearchFilterOption<WalletOperationType?>(
                label: withdrawPresentation.label,
                icon: withdrawPresentation.icon,
                value: WalletOperationType.withdraw,
              ),
            ],
            resultsCount: resultsCount,
            hasActiveFilters: hasActiveFilters,
            onClearAll: controller.clearFilters,
          ),
          SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: CustomButton.outline(
                  text: dateLabel,
                  prefix: const Icon(Icons.date_range_rounded, size: 18),
                  size: AppButtonSize.small,
                  onPressed: () async {
                    final initialRange = <DateTime?>[
                      if (from != null) DateTime.tryParse(from),
                      if (to != null) DateTime.tryParse(to),
                    ];
                    final selected = await CustomDatePickerModal.showBottomSheet(
                      context: context,
                      initialValue: initialRange,
                      mode: DatePickerSelectionMode.range,
                      title: 'تصفية حركات المحفظة حسب التاريخ',
                      showQuickPresets: true,
                    );
                    if (selected == null) return;
                    final values = selected.whereType<DateTime>().toList();
                    final formatter = DateFormat('yyyy-MM-dd');
                    controller.setDateFilter(
                      values.isNotEmpty ? formatter.format(values.first) : null,
                      values.length > 1 ? formatter.format(values.last) : null,
                    );
                  },
                ),
              ),
              if (hasDateFilter) ...[
                SizedBox(width: AppSpacing.xs),
                CustomButton.icon(
                  icon: Icons.close_rounded,
                  tooltip: 'مسح الفترة الزمنية',
                  dimension: 36,
                  onPressed: () => controller.setDateFilter(null, null),
                ),
              ],
            ],
          ),
        ],
      );
    });
  }
}
