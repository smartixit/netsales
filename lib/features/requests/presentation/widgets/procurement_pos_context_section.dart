import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/features/requests/presentation/controllers/pos_new_procurement_order_controller.dart';
import 'package:netsales/widgets/inputs/custom_context_option.dart';
import 'package:netsales/widgets/inputs/custom_context_picker_sheet.dart';
import 'package:netsales/widgets/inputs/custom_context_selector.dart';

/// Adapts the user's authorized POS entities to the shared context selector.
class ProcurementPosContextSection
    extends GetView<PosNewProcurementOrderController> {
  const ProcurementPosContextSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Obx(() {
      final isEditMode = controller.isEditing.value;
      final positions = controller.myPosList;
      final selected = controller.activePos;
      final isExpanded = controller.expandedProcurementContext.value == 'pos';
      final options = positions
          .map(
            (pos) => CustomContextOption(
              id: pos.posId,
              name: pos.posName,
              detail: pos.posAddress ?? 'نقطة بيع معتمدة',
              logoUrl: pos.posProfileLogoUrl,
              initial: TextFormatter.avatarInitial(
                pos.posName,
                fallback: 'ن',
              ),
              selected: pos.posId == controller.selectedPosId.value,
              onTap: () => controller.onPosSelected(pos.posId),
            ),
          )
          .toList(growable: false);

      return CustomContextSelector(
        title: 'نقطة البيع',
        subtitle: isEditMode
            ? 'نقطة البيع المستلمة (أطراف الطلب ثابتة أثناء التعديل)'
            : 'الموقع الذي سيستلم الباقات المورّدة',
        icon: Icons.storefront_rounded,
        accent: colors.secondary,
        selectedName: selected?.posName ?? 'اختر نقطة البيع',
        selectedDetail:
            selected?.posAddress ?? 'نقطة البيع المحددة لتنفيذ الطلب',
        selectedLogoUrl: selected?.posProfileLogoUrl,
        selectedInitial: TextFormatter.avatarInitial(
          selected?.posName,
          fallback: 'ن',
        ),
        isExpanded: isExpanded,
        canExpand: !isEditMode &&
            (options.length > 1 ||
                controller.hasMoreMyPos.value ||
                controller.posSearchQuery.value.isNotEmpty),
        isReadOnly: isEditMode,
        readOnlyBadgeText: 'للقراءة فقط',
        isLoading: controller.isLoadingMyPos.value,
        emptyMessage: positions.isEmpty && !controller.isLoadingMyPos.value
            ? 'لا توجد نقاط بيع معتمدة ومصرح بها لحسابك حالياً.'
            : null,
        onToggle: CustomContextPickerSheet.shouldUsePicker(
              optionCount: options.length,
              hasMore: controller.hasMoreMyPos.value,
              forcePicker: controller.posSearchQuery.value.isNotEmpty,
            )
            ? () => CustomContextPickerSheet.show(
                  title: 'اختيار نقطة البيع',
                  subtitle: 'ابحث بين نقاط البيع المصرح بها لحسابك.',
                  leadingIcon: Icons.storefront_rounded,
                  accent: colors.secondary,
                  optionsBuilder: () => controller.myPosPickerResults
                      .map(
                        (pos) => CustomContextOption(
                          id: pos.posId,
                          name: pos.posName,
                          detail: pos.posAddress ?? 'نقطة بيع معتمدة',
                          logoUrl: pos.posProfileLogoUrl,
                          initial: TextFormatter.avatarInitial(
                            pos.posName,
                            fallback: 'ن',
                          ),
                          selected: pos.posId == controller.selectedPosId.value,
                          onTap: () => controller.onPosSelected(pos.posId),
                        ),
                      )
                      .toList(growable: false),
                  onSearchChanged: controller.onPosSearchChanged,
                  initialQuery: controller.posSearchQuery.value,
                  hasMore: controller.hasMoreMyPos,
                  isLoading: controller.isLoadingMyPos,
                  isLoadingMore: controller.isLoadingMoreMyPos,
                  onLoadMore: controller.loadMoreMyPos,
                  filterLocally: false,
                  errorMessageBuilder: () => controller.posPickerErrorMessage.value,
                  onRetry: () => controller.loadMyPos(preserveSelection: true),
                )
            : controller.togglePosContextExpansion,
        options: options,
      );
    });
  }
}
