import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/features/reports/presentation/controllers/operational_reports_controller.dart';
import 'package:netsales/features/reports/presentation/mappers/operational_report_scope_option_mapper.dart';
import 'package:netsales/widgets/inputs/custom_context_picker_sheet.dart';
import 'package:netsales/widgets/inputs/custom_context_selector.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/feedback/states/custom_empty_state.dart';

/// Selects the report's POS scope only when the server definition allows it.
class OperationalReportScopeSelector extends StatelessWidget {
  const OperationalReportScopeSelector({
    required this.controller,
    super.key,
  });

  final OperationalReportsController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Obx(() {
      if (!controller.canSelectPosForReport) {
        return const SizedBox.shrink();
      }

      final links = controller.posOptions.toList(growable: false);
      final required = controller.isPosSelectionRequired;
      if (required &&
          links.isEmpty &&
          !controller.isLoadingPos.value &&
          controller.posError.value == null &&
          controller.posSearchQuery.isEmpty) {
        return const CustomEmptyState.compact(
          title: 'لا توجد نقاط بيع مرتبطة',
          subtitle:
              'يتطلب كشف محفظة نقطة البيع وجود نقطة بيع نشطة ومرتبطة بهذه الشبكة.',
          icon: Icons.storefront_outlined,
        );
      }

      final selectedId = controller.selectedPosId.value;
      final selectedLink = links.firstWhereOrNull(
        (link) => link.posId == selectedId,
      );
      final options = OperationalReportScopeOptionMapper.map(
        links: links,
        isRequired: required,
        selectedId: selectedId,
        onSelect: controller.selectPos,
      );
      final hasMore = controller.hasMorePosOptions.value;
      final canExpand = options.length > 1 ||
          hasMore ||
          controller.isLoadingPos.value ||
          controller.posError.value != null ||
          (required && selectedId == null) ||
          controller.posSearchQuery.isNotEmpty;
      final usePicker = CustomContextPickerSheet.shouldUsePicker(
        optionCount: options.length,
        hasMore: hasMore,
        forcePicker: links.length > CustomContextPickerSheet.inlineOptionLimit,
      );

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomContextSelector(
            title: 'نطاق نقطة البيع',
            subtitle: required
                ? 'هذا التقرير يتطلب تحديد نقطة بيع.'
                : 'اختياري: اعرض جميع نقاط البيع أو حدد نقطة بيع واحدة.',
            icon: Icons.storefront_outlined,
            accent: colors.primary,
            selectedName: required && selectedId == null
                ? 'اختر نقطة البيع'
                : controller.selectedPosDisplayName,
            selectedDetail: selectedLink?.pos?.posAddress ??
                (selectedId == null
                    ? 'نطاق التقرير الحالي'
                    : 'نقطة بيع مرتبطة بالشبكة'),
            selectedLogoUrl: selectedLink?.pos?.posProfileLogoUrl,
            selectedInitial: TextFormatter.avatarInitial(
              selectedLink?.displayPosName ?? controller.selectedPosDisplayName,
              fallback: 'ن',
            ),
            isExpanded: controller.isPosContextExpanded.value,
            canExpand: canExpand,
            isLoading: controller.isLoadingPos.value,
            emptyMessage: required &&
                    options.isEmpty &&
                    !controller.isLoadingPos.value
                ? 'لا توجد نقاط بيع نشطة مرتبطة بهذه الشبكة.'
                : null,
            onToggle: usePicker
                ? () => CustomContextPickerSheet.show(
                      title: 'اختيار نقطة البيع',
                      subtitle: required
                          ? 'اختر نقطة البيع التي سيُستخرج منها كشف المحفظة.'
                          : 'اختر نقطة بيع لتضييق نطاق التقرير، أو اعرض جميع نقاط البيع.',
                      leadingIcon: Icons.storefront_rounded,
                      accent: colors.primary,
                      optionsBuilder: () =>
                          OperationalReportScopeOptionMapper.map(
                            links: controller.posOptions.toList(
                              growable: false,
                            ),
                            isRequired: required,
                            selectedId: controller.selectedPosId.value,
                            onSelect: controller.selectPos,
                          ),
                      onSearchChanged: controller.searchPosOptions,
                      hasMore: controller.hasMorePosOptions,
                      isLoading: controller.isLoadingPos,
                      isLoadingMore: controller.isLoadingMorePos,
                      onLoadMore: () => controller.loadPosOptions(),
                      initialQuery: controller.posSearchQuery,
                      filterLocally: false,
                      errorMessageBuilder: () => controller.posError.value,
                      onRetry: () =>
                          controller.loadPosOptions(refresh: true),
                    )
                : controller.togglePosContextExpansion,
            options: options,
          ),
          if (controller.posError.value != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: CustomErrorState.compact(
                title: 'تعذر تحميل نقاط البيع',
                subtitle: controller.posError.value,
                onRetry: () => controller.loadPosOptions(refresh: true),
              ),
            ),
        ],
      );
    });
  }
}
