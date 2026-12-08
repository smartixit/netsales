import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales/core/routing/app_routes.dart';
import 'package:netsales/core/services/url_launcher_service.dart';
import 'package:netsales/features/commercial/presentation/controllers/pos_details_controller.dart';
import 'package:netsales/features/commercial/presentation/widgets/pos_details_content.dart';
import 'package:netsales/widgets/feedback/custom_state_view.dart';
import 'package:netsales/widgets/dialogs/custom_dialog.dart';
import 'package:netsales/widgets/feedback/states/custom_error_state.dart';
import 'package:netsales/widgets/foundation/custom_app_scaffold.dart';
import 'package:netsales/widgets/layouts/custom_refreshable_page.dart';

class PosDetailsScreen extends GetView<PosDetailsController> {
  const PosDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) => CustomAppScaffold(
    appBarTitle: 'ملف نقطة البيع',
    maxWidth: 760,
    applyDefaultContentPadding: true,
    body: CustomRefreshablePage(
      onRefresh: controller.load,
      maxContentWidth: 760,
      child: Obx(() {
        final pos = controller.pos.value;

        if (pos == null) {
          if (controller.isLoading.value) {
            return const CustomStateView.loading();
          }

          final errorMessage = controller.errorMessage.value;
          if (errorMessage != null) {
            return CustomErrorState.boxed(
              title: 'تعذر تحميل ملف نقطة البيع',
              subtitle: errorMessage,
              onRetry: controller.load,
            );
          }

          return const CustomStateView.notFound(
            title: 'بيانات نقطة البيع غير متاحة',
            subtitle: 'تعذر العثور على نقطة البيع المطلوبة.',
            presentation: CustomStatePresentation.boxed,
          );
        }

        return PosDetailsContent(
          pos: pos,
          errorMessage: controller.errorMessage.value,
          canOpenWalletStatement: controller.canOpenWalletStatement,
          canViewRelationships: controller.canViewRelationships,
          canManageMembers: controller.canManageMembers,
          canEdit: controller.canEdit,
          canDelete: controller.canDelete,
          onRetry: controller.load,
          onCopyReference: () =>
              UrlLauncherService.copyToClipboard(pos.displayReference),
          onCopyPhone: pos.hasPhoneNumber
              ? () => UrlLauncherService.copyToClipboard(pos.displayPhone)
              : null,
          onCopyEmail: pos.hasEmail
              ? () => UrlLauncherService.copyToClipboard(pos.displayEmail)
              : null,
          onOpenWallet: controller.openWalletStatement,
          onOpenRelationships: () => Get.toNamed<void>(
            AppRoutes.posEntityRelationships.replaceFirst(
              ':id',
              pos.posId.toString(),
            ),
          ),
          onOpenMembers: () => Get.toNamed<void>(
            AppRoutes.posEntityMembers.replaceFirst(
              ':id',
              pos.posId.toString(),
            ),
          ),
          onEdit: controller.editEntity,
          onDelete: controller.confirmDelete,
        );
      }),
    ),
  );
}
