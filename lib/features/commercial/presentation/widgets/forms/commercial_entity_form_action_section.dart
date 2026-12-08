import 'package:flutter/material.dart';
import 'package:netsales/core/constants/app_spacing.dart';
import 'package:netsales/widgets/buttons/custom_button.dart';
import 'package:netsales/widgets/cards/custom_surface_card.dart';

class CommercialEntityFormActionSection extends StatelessWidget {
  const CommercialEntityFormActionSection({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return CustomSurfaceCard(
      padding: EdgeInsets.all(AppSpacing.md),
      child: CustomButton.primary(
        text: label,
        prefix: Icons.check_circle_outline_rounded,
        loading: isLoading,
        onPressed: isLoading ? null : onPressed,
      ),
    );
  }
}
