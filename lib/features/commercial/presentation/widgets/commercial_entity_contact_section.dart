import 'package:flutter/material.dart';
import 'package:netsales/widgets/cards/custom_detail_info_section.dart';

/// Contact details shared by Network and POS entities.
class CommercialEntityContactSection extends StatelessWidget {
  const CommercialEntityContactSection({
    super.key,
    required this.ownerName,
    required this.phone,
    required this.email,
    this.onCopyPhone,
    this.onCopyEmail,
  });

  final String ownerName;
  final String phone;
  final String email;
  final VoidCallback? onCopyPhone;
  final VoidCallback? onCopyEmail;

  @override
  Widget build(BuildContext context) {
    return CustomDetailInfoSection(
      title: 'الهوية والتواصل',
      icon: Icons.contact_mail_outlined,
      children: [
        CustomDetailInfoTile(
          icon: Icons.person_outline_rounded,
          label: 'المالك',
          value: ownerName,
        ),
        const CustomDetailInfoDivider(),
        CustomDetailInfoTile(
          icon: Icons.phone_outlined,
          label: 'رقم الهاتف',
          value: phone,
          onCopy: onCopyPhone,
        ),
        const CustomDetailInfoDivider(),
        CustomDetailInfoTile(
          icon: Icons.email_outlined,
          label: 'البريد الإلكتروني',
          value: email,
          onCopy: onCopyEmail,
        ),
      ],
    );
  }
}
