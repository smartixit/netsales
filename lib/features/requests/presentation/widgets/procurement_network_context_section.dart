import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/utils/text_formatter.dart';
import 'package:netsales/features/requests/presentation/controllers/pos_new_procurement_order_controller.dart';
import 'package:netsales/widgets/inputs/custom_context_option.dart';
import 'package:netsales/widgets/inputs/custom_context_picker_sheet.dart';
import 'package:netsales/widgets/inputs/custom_context_selector.dart';

/// Adapts linked Network entities to the shared procurement context selector.
class ProcurementNetworkContextSection
    extends GetView<PosNewProcurementOrderController> {
  const ProcurementNetworkContextSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Obx(() {
      final isEditMode = controller.isEditing.value;
      final links = controller.linkedNetworks;
      final selected = controller.activeNetworkLink;
      final isExpanded =
          controller.expandedProcurementContext.value == 'network';
      final options = links
          .map(
            (link) => CustomContextOption(
              id: link.networkId,
              name: link.network?.networkName ?? 'شبكة #${link.networkId}',
              detail: link.network?.networkAddress ?? 'شبكة مورّدة مرتبطة',
              logoUrl: link.network?.networkProfileLogoUrl,
              initial: TextFormatter.avatarInitial(
                link.network?.networkName,
                fallback: 'ش',
              ),
              selected: link.networkId == controller.selectedNetworkId.value,
              onTap: () => controller.onNetworkSelected(link.networkId),
            ),
          )
          .toList(growable: false);

      return CustomContextSelector(
        title: 'الشبكة المورّدة',
        subtitle: isEditMode
            ? 'الجهة المورّدة للطلب (أطراف الطلب ثابتة أثناء التعديل)'
            : 'الجهة التي ستوفر الباقات والأسعار لهذا الطلب',
        icon: Icons.cell_tower_rounded,
        accent: colors.primary,
        selectedName: selected?.network?.networkName ?? 'اختر الشبكة المورّدة',
        selectedDetail:
            selected?.network?.networkAddress ??
            'حدد الشبكة المرتبطة بنقطة البيع',
        selectedLogoUrl: selected?.network?.networkProfileLogoUrl,
        selectedInitial: TextFormatter.avatarInitial(
          selected?.network?.networkName,
          fallback: 'ش',
        ),
        isExpanded: isExpanded,
        canExpand: !isEditMode &&
            (options.length > 1 ||
                controller.hasMoreLinkedNetworks.value ||
                controller.networkSearchQuery.value.isNotEmpty),
        isReadOnly: isEditMode,
        readOnlyBadgeText: 'للقراءة فقط',
        isLoading: controller.isLoadingNetworks.value,
        emptyMessage: links.isEmpty
            ? 'لا توجد شبكات مورّدة نشطة مرتبطة بنقطة البيع حالياً.'
            : null,
        onToggle: CustomContextPickerSheet.shouldUsePicker(
              optionCount: options.length,
              hasMore: controller.hasMoreLinkedNetworks.value,
              forcePicker: controller.networkSearchQuery.value.isNotEmpty,
            )
            ? () => CustomContextPickerSheet.show(
                  title: 'اختيار الشبكة المورّدة',
                  subtitle: 'ابحث بين الشبكات المرتبطة بنقطة البيع.',
                  leadingIcon: Icons.cell_tower_rounded,
                  accent: colors.primary,
                  optionsBuilder: () => controller.linkedNetworkPickerResults
                      .map(
                        (link) => CustomContextOption(
                          id: link.networkPosId,
                          name: link.network?.networkName ??
                              'شبكة #${link.networkId}',
                          detail: link.network?.networkAddress ??
                              'شبكة مورّدة مرتبطة',
                          logoUrl: link.network?.networkProfileLogoUrl,
                          initial: TextFormatter.avatarInitial(
                            link.network?.networkName,
                            fallback: 'ش',
                          ),
                          selected: link.networkId ==
                              controller.selectedNetworkId.value,
                          onTap: () => controller.onNetworkSelected(
                            link.networkId,
                          ),
                        ),
                      )
                      .toList(growable: false),
                  onSearchChanged: controller.onNetworkSearchChanged,
                  initialQuery: controller.networkSearchQuery.value,
                  hasMore: controller.hasMoreLinkedNetworks,
                  isLoading: controller.isLoadingNetworks,
                  isLoadingMore: controller.isLoadingMoreLinkedNetworks,
                  onLoadMore: controller.loadMoreLinkedNetworks,
                  filterLocally: false,
                  errorMessageBuilder: () => controller.networkPickerErrorMessage.value,
                  onRetry: () {
                    final posId = controller.selectedPosId.value;
                    if (posId != null) {
                      controller.loadLinkedNetworks(
                        posId,
                        preserveSelection: true,
                      );
                    }
                  },
                )
            : controller.toggleNetworkContextExpansion,
        options: options,
      );
    });
  }
}
