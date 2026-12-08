import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/utils/form_validators.dart';
import 'package:netsales/features/auth/domain/entities/directorate_entity.dart';
import 'package:netsales/features/auth/domain/entities/governorate_entity.dart';
import 'package:netsales/features/commercial/presentation/widgets/forms/commercial_entity_form_section_header.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/inputs/custom_dropdown.dart';
import 'package:netsales/widgets/inputs/custom_text_field.dart';

class CommercialEntityLocationFormSection extends StatelessWidget {
  const CommercialEntityLocationFormSection({
    super.key,
    required this.governorates,
    required this.directorates,
    required this.selectedGovernorate,
    required this.selectedDirectorate,
    required this.isLoadingGovernorates,
    required this.isLoadingDirectorates,
    required this.governoratesErrorMessage,
    required this.directoratesErrorMessage,
    required this.onGovernorateChanged,
    required this.onDirectorateChanged,
    required this.onRetryGovernorates,
    required this.onRetryDirectorates,
    required this.addressController,
  });

  final RxList<GovernorateEntity> governorates;
  final RxList<DirectorateEntity> directorates;
  final Rxn<GovernorateEntity> selectedGovernorate;
  final Rxn<DirectorateEntity> selectedDirectorate;
  final RxBool isLoadingGovernorates;
  final RxBool isLoadingDirectorates;
  final RxnString governoratesErrorMessage;
  final RxnString directoratesErrorMessage;
  final ValueChanged<GovernorateEntity?> onGovernorateChanged;
  final ValueChanged<DirectorateEntity?> onDirectorateChanged;
  final Future<void> Function() onRetryGovernorates;
  final Future<void> Function() onRetryDirectorates;
  final TextEditingController addressController;

  @override
  Widget build(BuildContext context) {
    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CommercialEntityFormSectionHeader(
            title: 'الموقع الجغرافي',
            icon: Icons.location_on_outlined,
          ),
          AppSpacing.vMd,
          Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomDropdown<GovernorateEntity>(
                  label: 'المحافظة',
                  hint: isLoadingGovernorates.value
                      ? 'جارٍ تحميل المحافظات...'
                      : 'اختر المحافظة',
                  prefixIcon: Icons.map_outlined,
                  items: governorates
                      .map(
                        (item) => DropdownItem<GovernorateEntity>(
                          value: item,
                          child: Text(item.governorateName),
                        ),
                      )
                      .toList(growable: false),
                  rxValue: selectedGovernorate,
                  itemSearchText: (item) => item.governorateName,
                  onChanged: onGovernorateChanged,
                  validator: (value) =>
                      value == null ? 'اختر المحافظة.' : null,
                ),
                if (governoratesErrorMessage.value != null) ...[
                  AppSpacing.vSm,
                  CustomStateView.error(
                    title: 'تعذر تحميل المحافظات',
                    subtitle: governoratesErrorMessage.value,
                    presentation: CustomStatePresentation.compact,
                    actionLabel: 'إعادة المحاولة',
                    onAction: onRetryGovernorates,
                  ),
                ],
              ],
            ),
          ),
          AppSpacing.vMd,
          Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomDropdown<DirectorateEntity>(
                  label: 'المديرية',
                  hint: isLoadingDirectorates.value
                      ? 'جارٍ تحميل المديريات...'
                      : 'اختر المديرية',
                  prefixIcon: Icons.location_city_outlined,
                  enabled:
                      selectedGovernorate.value != null &&
                      !isLoadingDirectorates.value,
                  items: directorates
                      .map(
                        (item) => DropdownItem<DirectorateEntity>(
                          value: item,
                          child: Text(item.directorateName),
                        ),
                      )
                      .toList(growable: false),
                  rxValue: selectedDirectorate,
                  itemSearchText: (item) => item.directorateName,
                  onChanged: onDirectorateChanged,
                  validator: (value) =>
                      value == null ? 'اختر المديرية.' : null,
                ),
                if (directoratesErrorMessage.value != null) ...[
                  AppSpacing.vSm,
                  CustomStateView.error(
                    title: 'تعذر تحميل المديريات',
                    subtitle: directoratesErrorMessage.value,
                    presentation: CustomStatePresentation.compact,
                    actionLabel: 'إعادة المحاولة',
                    onAction: onRetryDirectorates,
                  ),
                ],
              ],
            ),
          ),
          AppSpacing.vMd,
          CustomTextField(
            controller: addressController,
            label: 'العنوان التفصيلي',
            isRequired: false,
            validator: FormValidators.addressValidator(
              fieldName: 'العنوان',
              isRequired: false,
            ),
          ),
        ],
      ),
    );
  }
}
