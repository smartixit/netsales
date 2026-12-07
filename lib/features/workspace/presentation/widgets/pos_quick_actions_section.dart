import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/core/themes/app_colors.dart';
import 'package:netsales/core/themes/app_typography.dart';
import 'package:netsales/widgets/actions/custom_feature_action.dart';
import 'package:netsales/widgets/layouts/custom_grid_view.dart';

/// POS dashboard quick actions, grouped and adapted as one feature section.
class PosQuickActionsSection extends StatelessWidget {
  const PosQuickActionsSection({
    super.key,
    required this.onCreateOrder,
    required this.onOpenInvoices,
  });

  final VoidCallback onCreateOrder;
  final VoidCallback onOpenInvoices;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Row(
            children: [
              Icon(Icons.bolt_rounded, color: colors.primary, size: 20.r),
              AppSpacing.hSm,
              Text(
                'العمليات السريعة',
                style: AppTypography.titleSmall.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        AppSpacing.vMd,
        CustomGridView<int>(
          items: const [0, 1],
          maxItemWidth: Get.width / 2,
          mainAxisSpacing: AppSpacing.sm,
          crossAxisSpacing: AppSpacing.md,
          mainAxisExtent: 76,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, actionIndex, index) =>
              CustomFeatureAction.wide(
                title: actionIndex == 0 ? 'طلب توريد' : 'فواتيري',
                icon: actionIndex == 0
                    ? Icons.add_shopping_cart_rounded
                    : Icons.receipt_long_rounded,
                colorIndex: actionIndex + 4,
                onPressed: actionIndex == 0 ? onCreateOrder : onOpenInvoices,
              ),
        ),
      ],
    );
  }
}
