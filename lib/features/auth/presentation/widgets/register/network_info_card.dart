import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/features/auth/presentation/controllers/register_network_controller.dart';
import 'package:netsales/widgets/forms/entity_information_form_card.dart';
import 'package:netsales/features/auth/presentation/widgets/forms/administrative_location_fields.dart';

class NetworkInfoCard extends GetView<RegisterNetworkController> {
  const NetworkInfoCard({super.key});

  @override
  Widget build(BuildContext context) => EntityInformationFormCard(
    title: 'بيانات الشبكة والموقع',
    subtitle: 'المعلومات الأساسية وموقع التغطية',
    icon: Icons.hub_rounded,
    stepLabel: 'الخطوة 1 من 2',
    logo: controller.networkLogo,
    imageLabel: 'شعار الشبكة',
    nameController: controller.networkNameController,
    nameLabel: 'اسم الشبكة',
    nameFieldName: 'اسم الشبكة',
    nameHint: 'مثال: شبكة النور اللاسلكية',
    nameIcon: Icons.wifi_rounded,
    locationFields: AdministrativeLocationFields(
                  state: controller.locationState,
                ),
    addressController: controller.networkAddressController,
    addressHint: 'مثال: الشارع العام، بجوار البريد',
    addressFieldName: 'عنوان الشبكة',
    emailController: controller.networkEmailController,
    emailLabel: 'البريد الإلكتروني للشبكة',
    emailHint: 'info@network.com',
    emailFieldName: 'بريد الشبكة',
  );
}
