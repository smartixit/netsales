import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/features/commercial/presentation/controllers/pos_form_controller.dart';
import 'package:netsales/features/commercial/presentation/flows/commercial_entity_form_submit_flow.dart';
import 'package:netsales/features/commercial/presentation/widgets/forms/commercial_entity_form_action_section.dart';
import 'package:netsales/features/commercial/presentation/widgets/forms/commercial_entity_form_scroll_view.dart';
import 'package:netsales/features/commercial/presentation/widgets/forms/commercial_entity_identity_form_section.dart';
import 'package:netsales/features/commercial/presentation/widgets/forms/commercial_entity_location_form_section.dart';
import 'package:netsales/features/commercial/presentation/widgets/forms/pos_contact_form_section.dart';
import 'package:netsales/widgets/cards/custom_page_hero_card.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';

class PosFormScreen extends GetView<PosFormController> {
  const PosFormScreen({super.key});

  @override
  Widget build(BuildContext context) => CustomAppScaffold(
    appBarTitle: controller.isEditing
        ? 'تعديل بيانات نقطة البيع'
        : 'إنشاء نقطة بيع',
    maxWidth: 680,
    applyDefaultContentPadding: true,
    body: CommercialEntityFormScrollView(
      child: Obx(() {
        if (controller.errorMessage.value != null &&
            !controller.isLoading.value) {
          return CustomStateView.error(
            title: 'تعذر فتح نموذج نقطة البيع',
            subtitle: controller.errorMessage.value,
            actionLabel: 'إعادة المحاولة',
            onAction: controller.retryInitialize,
          );
        }
        if (controller.isLoading.value) {
          return const CustomStateView.loading();
        }

        return Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomPageHeroCard(
                title: controller.isEditing
                    ? 'تعديل نقطة البيع'
                    : 'إنشاء نقطة بيع جديدة',
                subtitle:
                    'بيانات الكيان الأساسية فقط؛ لا تتغير العلاقات أو العضويات أو الالتزامات المالية هنا.',
                icon: Icons.storefront_rounded,
              ),
              AppSpacing.vMd,
              CommercialEntityIdentityFormSection(
                entityLabel: 'نقطة البيع',
                nameController: controller.nameController,
                logo: controller.logo,
                existingLogoUrl: controller.existingLogoUrl,
              ),
              AppSpacing.vMd,
              PosContactFormSection(
                emailController: controller.emailController,
              ),
              AppSpacing.vMd,
              CommercialEntityLocationFormSection(
                governorates: controller.governorates,
                directorates: controller.directorates,
                selectedGovernorate: controller.selectedGovernorate,
                selectedDirectorate: controller.selectedDirectorate,
                isLoadingGovernorates: controller.isLoadingGovernorates,
                isLoadingDirectorates: controller.isLoadingDirectorates,
                governoratesErrorMessage:
                    controller.governoratesErrorMessage,
                directoratesErrorMessage:
                    controller.directoratesErrorMessage,
                onGovernorateChanged: controller.onGovernorateChanged,
                onDirectorateChanged: (value) {
                  controller.selectedDirectorate.value = value;
                },
                onRetryGovernorates: controller.retryLoadGovernorates,
                onRetryDirectorates: controller.retryLoadDirectorates,
                addressController: controller.addressController,
              ),
              AppSpacing.vLg,
              Obx(
                () => CommercialEntityFormActionSection(
                  label: controller.isEditing
                      ? 'حفظ التعديلات'
                      : 'إنشاء نقطة البيع',
                  isLoading: controller.isSaving.value,
                  onPressed: () => CommercialEntityFormSubmitFlow.submit(
                    formKey: controller.formKey,
                    save: controller.save,
                  ),
                ),
              ),
              AppSpacing.vLg,
            ],
          ),
        );
      }),
    ),
  );
}
