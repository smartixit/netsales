import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/features/membership/domain/entities/membership_role_entity.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/inputs/custom_dropdown.dart';
import 'package:netsales/widgets/inputs/custom_phone_field.dart';

/// واجهة سفلية تصريحية لإدخال بيانات العضو الجديد.
class AddMemberSheet extends StatelessWidget {
  const AddMemberSheet({
    super.key,
    required this.assignableRoles,
    required this.formKey,
    required this.phoneController,
    required this.roleNotifier,
    required this.statusNotifier,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final List<MembershipRoleEntity> assignableRoles;
  final GlobalKey<FormState> formKey;
  final TextEditingController phoneController;
  final ValueNotifier<int?> roleNotifier;
  final ValueNotifier<String?> statusNotifier;
  final RxBool isSubmitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(
            () => CustomPhoneField(
              controller: phoneController,
              label: 'رقم هاتف المستخدم',
              hint: '77XXXXXXX',
              textInputAction: TextInputAction.next,
              enabled: !isSubmitting.value,
            ),
          ),
          AppSpacing.vMd,
          CustomDropdown<int>(
            label: 'الدور الوظيفي',
            hint: 'اختر الدور والصلاحيات الممنوحة للعضو',
            valueListenable: roleNotifier,
            items: assignableRoles
                .map(
                  (role) => DropdownItem<int>(
                    value: role.roleId,
                    child: Text(role.roleName),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) roleNotifier.value = value;
            },
          ),
          AppSpacing.vMd,
          CustomDropdown<String>(
            label: 'حالة التفعيل الأولية',
            hint: 'اختر حالة الحساب عند الإضافة',
            valueListenable: statusNotifier,
            items: const [
              DropdownItem(value: 'ACTIVE', child: Text('نشط ومفعل فورياً')),
              DropdownItem(
                value: 'INVITED',
                child: Text('بانتظار التأكيد (مدعو)'),
              ),
              DropdownItem(value: 'SUSPENDED', child: Text('موقوف مؤقتاً')),
            ],
            onChanged: (value) {
              if (value != null) statusNotifier.value = value;
            },
          ),
          AppSpacing.vLg,
          Obx(
            () => CustomButton.primary(
              text: 'إضافة العضو',
              icon: Icons.check_rounded,
              loading: isSubmitting.value,
              onPressed: onSubmit,
            ),
          ),
        ],
      ),
    );
  }
}
