import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/features/commercial/presentation/controllers/network_form_controller.dart';
import 'package:netsales/features/commercial/presentation/flows/commercial_entity_form_submit_flow.dart';
import 'package:netsales/features/commercial/presentation/widgets/forms/commercial_entity_form_action_section.dart';
import 'package:netsales/features/commercial/presentation/widgets/forms/commercial_entity_form_scroll_view.dart';
import 'package:netsales/widgets/cards/custom_page_hero_card.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/forms/entity_information_form_card.dart';
import 'package:netsales/features/auth/presentation/widgets/forms/administrative_location_fields.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';

class NetworkFormScreen extends GetView<NetworkFormController> {
  const NetworkFormScreen({super.key});

  @override
  Widget build(BuildContext context) => CustomAppScaffold(
    appBarTitle: controller.isEditing ? 'تعديل بيانات الشبكة' : 'إنشاء شبكة',
    maxWidth: 680,
    applyDefaultContentPadding: true,
    body: CommercialEntityFormScrollView(
      child: Obx(() {
        if (controller.errorMessage.value != null &&
            !controller.isLoading.value) {
          return CustomStateView.error(
            title: 'تعذر فتح نموذج الشبكة',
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
                    ? 'تعديل الشبكة'
                    : 'إنشاء شبكة جديدة',
                subtitle: 'بيانات الكيان الأساسية فقط؛ لا تتغير العلاقات أو العضويات أو الالتزامات المالية هنا.',
                icon: Icons.hub_rounded,
              ),
              AppSpacing.vMd,
              EntityInformationFormCard(
                title: 'بيانات الشبكة والموقع',
                subtitle: 'المعلومات الأساسية وموقع التغطية',
                icon: Icons.hub_rounded,
                logo: controller.logo,
                imageLabel: 'شعار الشبكة',
                existingLogoUrl: controller.existingLogoUrl,
                onLogoChanged: controller.onLogoChanged,
                onLogoRemoved: controller.onLogoRemoved,
                nameController: controller.nameController,
                nameLabel: 'اسم الشبكة',
                nameFieldName: 'اسم الشبكة',
                nameHint: 'مثال: شبكة النور اللاسلكية',
                nameIcon: Icons.wifi_rounded,
                locationFields: AdministrativeLocationFields(
                  state: controller.locationState,
                ),
                addressController: controller.addressController,
                addressHint: 'مثال: الشارع العام، بجوار البريد',
                addressFieldName: 'عنوان الشبكة',
                emailController: controller.emailController,
                emailLabel: 'البريد الإلكتروني للشبكة',
                emailHint: 'info@network.com',
                emailFieldName: 'بريد الشبكة',
              ),
              AppSpacing.vLg,
              Obx(
                () => CommercialEntityFormActionSection(
                  label: controller.isEditing
                      ? 'حفظ التعديلات'
                      : 'إنشاء الشبكة',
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
