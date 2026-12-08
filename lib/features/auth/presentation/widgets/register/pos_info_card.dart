import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/features/auth/presentation/controllers/register_pos_controller.dart';
import 'package:netsales/widgets/forms/entity_information_form_card.dart';
import 'package:netsales/features/auth/presentation/widgets/forms/administrative_location_fields.dart';

class PosInfoCard extends GetView<RegisterPosController> {
  const PosInfoCard({super.key});

  @override
  Widget build(BuildContext context) => EntityInformationFormCard(
    title: 'بيانات نقطة البيع والموقع',
    subtitle: 'المعلومات التجارية وموقع المحل',
    icon: Icons.storefront_rounded,
    stepLabel: 'الخطوة 1 من 2',
    logo: controller.posLogo,
    imageLabel: 'شعار أو واجهة نقطة البيع',
    nameController: controller.posNameController,
    nameLabel: 'اسم نقطة البيع / المحل',
    nameFieldName: 'اسم نقطة البيع',
    nameHint: 'مثال: سوبرماركت الأمانة / مركز النور',
    nameIcon: Icons.store_outlined,
    locationFields: AdministrativeLocationFields(
                  state: controller.locationState,
                ),
    addressController: controller.posAddressController,
    addressHint: 'مثال: الشارع العام، بجوار مسجد الفاروق',
    addressFieldName: 'عنوان نقطة البيع',
    emailController: controller.posEmailController,
    emailLabel: 'البريد الإلكتروني لنقطة البيع',
    emailHint: 'pos@example.com',
    emailFieldName: 'بريد نقطة البيع',
  );
}
