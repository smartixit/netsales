import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/features/auth/domain/entities/directorate_entity.dart';
import 'package:netsales/features/auth/domain/entities/governorate_entity.dart';
import 'package:netsales/features/auth/presentation/controllers/administrative_location_state.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/inputs/custom_dropdown.dart';

/// Shared governorate/directorate fields and their complete async states.
///
/// Registration, create, and edit forms all use this component. Empty results,
/// reference endpoint failures, retries, and dependent-field loading therefore
/// have one presentation and interaction contract.
class AdministrativeLocationFields extends StatelessWidget {
  const AdministrativeLocationFields({
    super.key,
    required this.state,
  });

  final AdministrativeLocationState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AdministrativeLocationDropdownField<GovernorateEntity>(
          label: 'المحافظة',
          hint: 'اختر المحافظة',
          loadingTitle: 'جارٍ تحميل المحافظات',
          emptyTitle: 'لا توجد محافظات متاحة',
          emptySubtitle: 'تعذر العثور على محافظات يمكن الاختيار منها حالياً.',
          errorTitle: 'تعذر تحميل المحافظات',
          prefixIcon: Icons.map_outlined,
          items: state.governorates,
          selectedValue: state.selectedGovernorate,
          isLoading: state.isLoadingGovernorates,
          errorMessage: state.governoratesErrorMessage,
          itemLabel: (item) => item.governorateName,
          onChanged: state.onGovernorateChanged,
          onRetry: state.retryGovernorates,
          validator: (value) =>
              value == null ? 'يرجى اختيار المحافظة.' : null,
        ),
        AppSpacing.vMd,
        _AdministrativeLocationDropdownField<DirectorateEntity>(
          label: 'المديرية',
          hint: 'اختر المديرية',
          loadingTitle: 'جارٍ تحميل المديريات',
          emptyTitle: 'لا توجد مديريات لهذه المحافظة',
          emptySubtitle: 'لا توجد مديريات متاحة ضمن المحافظة المحددة حالياً.',
          errorTitle: 'تعذر تحميل المديريات',
          prefixIcon: Icons.location_city_outlined,
          items: state.directorates,
          selectedValue: state.selectedDirectorate,
          isLoading: state.isLoadingDirectorates,
          errorMessage: state.directoratesErrorMessage,
          itemLabel: (item) => item.directorateName,
          parentGovernorate: state.selectedGovernorate,
          waitingForParentTitle: 'اختر المحافظة أولاً',
          waitingForParentSubtitle:
              'تظهر المديريات بعد تحديد المحافظة التي تتبع لها.',
          onChanged: state.onDirectorateChanged,
          onRetry: state.retryDirectorates,
          validator: (value) =>
              value == null ? 'يرجى اختيار المديرية.' : null,
        ),
      ],
    );
  }
}

class _AdministrativeLocationDropdownField<T> extends StatelessWidget {
  const _AdministrativeLocationDropdownField({
    required this.label,
    required this.hint,
    required this.loadingTitle,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.errorTitle,
    required this.prefixIcon,
    required this.items,
    required this.selectedValue,
    required this.isLoading,
    required this.errorMessage,
    required this.itemLabel,
    required this.onChanged,
    required this.onRetry,
    required this.validator,
    this.parentGovernorate,
    this.waitingForParentTitle,
    this.waitingForParentSubtitle,
  });

  final String label;
  final String hint;
  final String loadingTitle;
  final String emptyTitle;
  final String emptySubtitle;
  final String errorTitle;
  final IconData prefixIcon;
  final RxList<T> items;
  final Rxn<T> selectedValue;
  final RxBool isLoading;
  final RxnString errorMessage;
  final String Function(T item) itemLabel;
  final ValueChanged<T?> onChanged;
  final Future<void> Function() onRetry;
  final String? Function(T?) validator;
  final Rxn<GovernorateEntity>? parentGovernorate;
  final String? waitingForParentTitle;
  final String? waitingForParentSubtitle;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (parentGovernorate != null && parentGovernorate!.value == null) {
        return CustomStateView.empty(
          title: waitingForParentTitle ?? 'اختر المحافظة أولاً',
          subtitle: waitingForParentSubtitle,
          icon: prefixIcon,
          presentation: CustomStatePresentation.compact,
        );
      }

      final options = items.toList(growable: false);
      final hasOptions = options.isNotEmpty;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasOptions)
            CustomDropdown<T>(
              label: label,
              hint: hint,
              prefixIcon: prefixIcon,
              items: options
                  .map(
                    (item) => DropdownItem<T>(
                      value: item,
                      child: Text(
                        itemLabel(item),
                        style: AppTypography.bodyMedium,
                      ),
                    ),
                  )
                  .toList(growable: false),
              rxValue: selectedValue,
              itemSearchText: itemLabel,
              onChanged: onChanged,
              enabled: !isLoading.value && errorMessage.value == null,
              validator: validator,
            ),
          if (isLoading.value) ...[
            if (hasOptions) AppSpacing.vSm,
            CustomStateView.loading(
              title: loadingTitle,
              presentation: CustomStatePresentation.compact,
              showLoadingSkeleton: false,
            ),
          ] else if (errorMessage.value != null) ...[
            if (hasOptions) AppSpacing.vSm,
            CustomStateView.error(
              title: errorTitle,
              subtitle: errorMessage.value,
              presentation: CustomStatePresentation.compact,
              actionLabel: 'إعادة المحاولة',
              onAction: onRetry,
            ),
          ] else if (!hasOptions) ...[
            CustomStateView.empty(
              title: emptyTitle,
              subtitle: emptySubtitle,
              presentation: CustomStatePresentation.compact,
              actionLabel: 'إعادة تحميل',
              actionIcon: Icons.refresh_rounded,
              onAction: onRetry,
            ),
          ],
        ],
      );
    });
  }
}
