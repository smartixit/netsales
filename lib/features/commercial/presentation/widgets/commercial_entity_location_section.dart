import 'package:flutter/material.dart';
import 'package:netsales/widgets/cards/custom_detail_info_section.dart';

/// Administrative address and lifecycle information shared by Network and POS.
class CommercialEntityLocationSection extends StatelessWidget {
  const CommercialEntityLocationSection({
    super.key,
    required this.administrativeArea,
    required this.location,
    required this.createdAt,
    this.updatedAt,
  });

  final String administrativeArea;
  final String location;
  final String createdAt;
  final String? updatedAt;

  @override
  Widget build(BuildContext context) {
    return CustomDetailInfoSection(
      title: 'الموقع والسجل',
      icon: Icons.location_on_outlined,
      children: [
        CustomDetailInfoTile(
          icon: Icons.map_outlined,
          label: 'المحافظة والمديرية',
          value: administrativeArea,
        ),
        const CustomDetailInfoDivider(),
        CustomDetailInfoTile(
          icon: Icons.home_work_outlined,
          label: 'العنوان',
          value: location,
        ),
        const CustomDetailInfoDivider(),
        CustomDetailInfoTile(
          icon: Icons.calendar_today_outlined,
          label: 'تاريخ الإنشاء',
          value: createdAt,
        ),
        if (updatedAt != null && updatedAt!.isNotEmpty) ...[
          const CustomDetailInfoDivider(),
          CustomDetailInfoTile(
            icon: Icons.update_rounded,
            label: 'آخر تحديث',
            value: updatedAt!,
          ),
        ],
      ],
    );
  }
}
