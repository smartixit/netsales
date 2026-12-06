import 'package:flutter/material.dart';
import 'package:netsales/features/commercial/presentation/widgets/commercial_partner_action_bar.dart';

/// شريط إجراءات بطاقة الشريك؛ يحتفظ بإجراء الملف وقائمة الخيارات الثانوية.
class CommercialPartnerCardActions extends StatelessWidget {
  const CommercialPartnerCardActions({
    super.key,
    required this.onViewDetails,
    required this.onMoreActions,
    this.isNetworkView = true,
  });

  final VoidCallback onViewDetails;
  final VoidCallback onMoreActions;
  final bool isNetworkView;

  @override
  Widget build(BuildContext context) {
    return CommercialPartnerActionBar(
      isNetworkView: isNetworkView,
      onViewDetails: onViewDetails,
      onMoreActions: onMoreActions,
    );
  }
}
